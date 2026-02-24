#include "types.h"
#include "param.h"
#include "memlayout.h"
#include "spinlock.h"
#include "riscv.h"
#include "defs.h"
#include "slab.h"
#include "list.h"
#include "debug.h"
#include "proc.h"

void print_kmem_cache(struct kmem_cache *cache, void (*slab_obj_printer)(void *)){
  acquire(&cache->lock);
  debug("[SLAB] kmem_cache { name: %s, object_size: %u, at: %p, in_cache_obj: %d } \n", cache->name, cache->object_size, cache, cache->ObjectCount_per_cache);  //內部碎裂問題 
  debug("[SLAB] \t[ cache   slabs ] \n");
  debug("[SLAB] \t\t[ slab %p ] { freelist: %p, nxt: %p } \n", cache, cache->freelist, (void *)0);
  struct run *obj = (struct run *)((char *)cache + sizeof(Kmem_cache));
  //void *base = (void *)((char *)cache + sizeof(Slab));

  uint64 asPtrVal;
  for(int i = 0; i < cache->ObjectCount_per_cache; i++){
    //void *obj = (void *)((char *)base + i * cache->object_size);
    asPtrVal = *(uint64 *)obj;
    debug("[SLAB] \t\t\t[ idx %d ] { addr: %p, as_ptr: %p, as_obj: {", i, obj, (void *)asPtrVal);
    slab_obj_printer((void *)obj);
    debug("} } \n");
    obj = (struct run *)((char *)obj + cache->object_size);
  }
 
  if(!list_empty(&cache->slab_partial)){
    debug("[SLAB] \t[ partial slabs ] \n");
    struct list_head *pos, *next;
    list_for_each_safe(pos, next, &cache->slab_partial){
      Slab *slab = list_entry(pos, Slab, slab_list);
      debug("[SLAB] \t\t[ slab %p ] { freelist: %p, nxt: %p } \n", slab, slab->freelist, list_entry(slab->slab_list.next, Slab, slab_list));
      //void *base = (void *)((char *)slab + sizeof(Slab));
      struct run *obj = (struct run *)((char *)slab + sizeof(Slab));
      int count = cache->ObjectCount_per_slab;
      uint64 asPtrVal;
      for (int i = 0; i < count; i++) {
        //void *obj = (void *)((char *)base + i * cache->object_size);
        asPtrVal = *(uint64 *)obj;
        debug("[SLAB] \t\t\t[ idx %d ] { addr: %p, as_ptr: %p, as_obj: {", i, obj, (void *)asPtrVal);
        slab_obj_printer((void *)obj);
        obj = (struct run *)((char *)obj + cache->object_size);
        debug("} } \n");
          
      }
    }
  }
  
  
  debug("[SLAB] print_kmem_cache end \n");
  release(&cache->lock);
}

// int count_free_obj_in_slab(Slab *slab){
//   int cnt = 0;
//   struct run *obj = slab->freelist;
//   while(obj != 0){
//     cnt++;
//     obj = obj->next;
//   }
//   return cnt;
// }

struct kmem_cache *kmem_cache_create(char *name, uint object_size)
{
  // TODO: Implement kmem_cache_create
  Kmem_cache *cache = (Kmem_cache *)kalloc();
  if (cache == 0) return 0;

  memset(cache, 0, sizeof(Kmem_cache));
  strncpy(cache->name, name, sizeof(cache->name) - 1);
  cache->name[sizeof(cache->name) - 1] = '\0';

  INIT_LIST_HEAD(&cache->slab_full);
  INIT_LIST_HEAD(&cache->slab_partial);
  INIT_LIST_HEAD(&cache->slab_free);

  cache->object_size = object_size;
  cache->ObjectCount_per_slab = (PGSIZE - sizeof(Slab)) / object_size;
  initlock(&cache->lock, "kmem_cache");
  
  //碎片化
  cache->ObjectCount_per_cache = (PGSIZE - sizeof(Kmem_cache)) / object_size;
  struct run *obj = (struct run *)((char *)cache + sizeof(Kmem_cache));
  cache->freelist = (struct run *)obj;

  for (int i = 0; i < cache->ObjectCount_per_cache - 1; i++) {
      obj->next = (struct run *)((char *)obj + cache->object_size);
      obj = obj->next;
  }
  obj->next = 0;  // Last object points to NULL

  debug("[SLAB] New kmem_cache (name: %s, object size: %u bytes, at: %p, max objects per slab: %d, support in cache obj: %d) is created \n", name, object_size, cache, cache->ObjectCount_per_slab, cache->ObjectCount_per_cache);
  return cache;
}


void kmem_cache_destroy(struct kmem_cache *cache)
{
  // TODO: Implement kmem_cache_destroy (will not be tested)
  printf("[SLAB] TODO: kmem_cache_destroy is not yet implemented \n");
  acquire(&cache->lock);

  release(&cache->lock);
  kfree((void *)cache);
}


Slab *kmem_cache_grow(struct kmem_cache *cache){

  // 把這頁的開頭當作 slab metadata
  Slab *slab = (Slab *)kalloc();
  if (slab == 0) return 0;
  list_add(&slab->slab_list, &cache->slab_free);
 
  // 建立 freelist
  struct run *obj = (struct run *)((char *)slab + sizeof(Slab));
  slab->freelist = (struct run *)obj;
  slab->freelist->cnt = cache->ObjectCount_per_slab;

  for (uint i = 0; i < cache->ObjectCount_per_slab - 1; i++) {
      obj->next = (struct run *)((char *)obj + cache->object_size);
      obj = obj->next;
  }
  obj->next = 0;  // Last object points to NULL
  cache->available_slab++;
  // for (int i = 0; i < cache->ObjectCount_per_slab - 1; i++) {
  //   void *cur = obj_start + i * cache->ObjectCount_per_slab;
  //   void *nxt = obj_start + (i + 1) * cache->ObjectCount_per_slab;
  //   *(void **)cur = nxt; // 將當前物件的起始位址存下一個物件指標
  // }

  debug("[SLAB] A new slab %p (%s) is allocated \n", slab, cache->name);
  return slab;
}



void *kmem_cache_alloc(struct kmem_cache *cache)
{
  // TODO: Implement kmem_cache_alloc
  
  acquire(&cache->lock);
  debug("[SLAB] Alloc request on cache %s \n", cache->name);
  Slab *s = 0;
  struct run *obj;
  if (cache->freelist != 0) {
    obj = cache->freelist;
    cache->freelist = obj->next;
    debug("[SLAB] Object %p in slab %p (%s) is allocated and initialized \n", obj, cache, cache->name);
  }
  else{
    if(!list_empty(&cache->slab_partial)){
      s = list_first_entry(&cache->slab_partial, Slab, slab_list);
    } 
    else if(!list_empty(&cache->slab_free)){
      s = list_first_entry(&cache->slab_free, Slab, slab_list);
      list_move(&s->slab_list, &cache->slab_partial);
    } 
    else {
      s = kmem_cache_grow(cache);
      if (s == 0) {
        release(&cache->lock);
        return 0;
      }
      list_move(&s->slab_list, &cache->slab_partial);
    }
    s->freelist->cnt--;
    obj = s->freelist;
    s->freelist = obj->next;
    if(s->freelist == 0){
      list_move(&s->slab_list, &cache->slab_full);
      cache->available_slab--;
    }
    debug("[SLAB] Object %p in slab %p (%s) is allocated and initialized \n", obj, s, cache->name);
  }  

  
  
  memset(obj, 0, cache->object_size);

  release(&cache->lock);
  return obj;
}

void kmem_cache_free(struct kmem_cache *cache, void *obj)
{
  // TODO: Implement kmem_cache_free
  
  acquire(&cache->lock); // acquire the lock before modification
  struct run *r = (struct run *)obj;
  Slab *slab = (Slab *)((uint64)obj & ~(PGSIZE - 1)); // 找出物件所屬 slab
  debug("[SLAB] Free %p in slab %p (%s) \n", obj, slab, cache->name);

  if((void *)slab == (void *)cache){
    r->next = cache->freelist;
    cache->freelist = r;
    debug("[SLAB] End of free \n");
    release(&cache->lock);
    return;
  }
  else{
    r->next = slab->freelist; 
    slab->freelist = r;
    slab->freelist->cnt++;
    //int free_obj = count_free_obj_in_slab(slab);
    if(slab->freelist->cnt == cache->ObjectCount_per_slab){
      list_move(&slab->slab_list, &cache->slab_free);
      if(cache->available_slab + (cache->freelist != 0) > MP2_MIN_AVAIL_SLAB && !list_empty(&cache->slab_free)){
      Slab *iter = list_first_entry(&cache->slab_free, Slab, slab_list);
      debug("[SLAB] Slab %p (%s) is freed due to save memory \n", iter, cache->name);
      list_del(&iter->slab_list);
      kfree((void *)iter);
      cache->available_slab--;
    
  }
    }
    else if(slab->freelist->cnt == 1){
      list_move(&slab->slab_list, &cache->slab_partial);
      cache->available_slab++;
    }
  }
 
  

   
  
  // if(cache->available_slab + (cache->freelist != 0) > MP2_MIN_AVAIL_SLAB && !list_empty(&cache->slab_free)){
  //   Slab *iter = list_first_entry(&cache->slab_free, Slab, slab_list);
  //   debug("[SLAB] Slab %p (%s) is freed due to save memory \n", iter, cache->name);
  //   list_del(&iter->slab_list);
  //   kfree((void *)iter);
  //   cache->available_slab--;
    
  // }
  debug("[SLAB] End of free \n");
  release(&cache->lock); // release the lock before return
  return;
}
