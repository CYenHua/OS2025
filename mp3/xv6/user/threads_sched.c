#include "kernel/types.h"
#include "user/user.h"
#include "user/list.h"
#include "user/threads.h"
#include "user/threads_sched.h"
#include <limits.h>
#define NULL 0

/* default scheduling algorithm */
#ifdef THREAD_SCHEDULER_DEFAULT
struct threads_sched_result schedule_default(struct threads_sched_args args)
{
    struct thread *thread_with_smallest_id = NULL;
    struct thread *th = NULL;
    list_for_each_entry(th, args.run_queue, thread_list) {
        if (thread_with_smallest_id == NULL || th->ID < thread_with_smallest_id->ID)
            thread_with_smallest_id = th;
    }

    struct threads_sched_result r;
    if (thread_with_smallest_id != NULL) {
        r.scheduled_thread_list_member = &thread_with_smallest_id->thread_list;
        r.allocated_time = thread_with_smallest_id->remaining_time;
    } else {
        r.scheduled_thread_list_member = args.run_queue;
        r.allocated_time = 1;
    }

    return r;
}
#endif

/* MP3 Part 1 - Non-Real-Time Scheduling */

// HRRN


#ifdef THREAD_SCHEDULER_HRRN
struct threads_sched_result schedule_hrrn(struct threads_sched_args args)
{
    struct threads_sched_result r;
    // TO DO
    int WB = -1, B = -1;
    struct thread *pos;
    struct thread *tmp;
    if(!list_empty(args.run_queue)){
        list_for_each_entry(pos, args.run_queue, thread_list){
            if(WB == -1){
                WB = args.current_time - pos->arrival_time + pos->processing_time;
                B = pos->processing_time;
                tmp = pos;  
            }
            else{
                if((args.current_time - pos->arrival_time + pos->processing_time) * B > WB * pos->processing_time){
                    WB = args.current_time - pos->arrival_time + pos->processing_time;
                    B = pos->processing_time;
                    tmp = pos;
                }
            }

        }
        r.scheduled_thread_list_member = &tmp->thread_list;
        r.allocated_time = tmp->remaining_time;

    }
    else{
        r.scheduled_thread_list_member = args.run_queue;
        r.allocated_time = 1;
    }
   

    return r;
}
#endif

#ifdef THREAD_SCHEDULER_PRIORITY_RR
// priority Round-Robin(RR)
struct threads_sched_result schedule_priority_rr(struct threads_sched_args args) 
{
    struct threads_sched_result r;
    struct thread *pos;
    static int prevID = -1;
    static int prevPri = 200;
    // TO DO
    if(!list_empty(args.run_queue)){
        int cnt = 0;
        int smallest_priority = 200;
        int smallest_i = 100;
        int need_rr = 0;
        struct thread *tmp = NULL;
        list_for_each_entry(pos, args.run_queue, thread_list){
            //printf("ID%d, prev%d, priority%d, %d\n", pos->ID, prevID, pos->priority, prevPri);
            if(prevID != -1){

                if(pos->priority == prevPri){
                    cnt++;
                    if(pos->ID > prevID && pos->ID < smallest_i){
                        smallest_i = pos->ID;
                        tmp = pos;
                       

                    }
                    
                }
                if(cnt > 1) need_rr = 1;
            }
            else{
                if(pos->priority < smallest_priority){
                    cnt = 1;
                    tmp = pos;
                    smallest_priority = pos->priority;
                    smallest_i = pos->ID;
                }
                else if(pos->priority == smallest_priority){
                    cnt++;
                    need_rr = 1;
                    if(pos->ID < smallest_i){
                        smallest_i = pos->ID;
                        tmp = pos;
                    }
                }

            }
        }
        //printf("\n");
        if(tmp == NULL){
            smallest_i = 200;
            list_for_each_entry(pos, args.run_queue, thread_list){
                if(pos->priority == prevPri){
                    cnt++;
                    if(pos->ID < smallest_i){
                        smallest_i = pos->ID;
                        tmp = pos;
                    }
                    
                    if(cnt > 1) need_rr = 1;
                }
            }
        }

        r.scheduled_thread_list_member = &tmp->thread_list;
        if(need_rr == 1){
            r.allocated_time = (tmp->remaining_time < args.time_quantum)? tmp->remaining_time : args.time_quantum;
            prevID = tmp->ID;
            prevPri = tmp->priority;
        }
        else{
            r.allocated_time = tmp->remaining_time;
            prevID = -1;
        }
       
    }
    else{
        r.scheduled_thread_list_member = args.run_queue;
        r.allocated_time = 1;
    }
    



    return r;
}
#endif

/* MP3 Part 2 - Real-Time Scheduling*/

#if defined(THREAD_SCHEDULER_EDF_CBS) || defined(THREAD_SCHEDULER_DM)
static struct thread *__check_deadline_miss(struct list_head *run_queue, int current_time)
{
    struct thread *th = NULL;
    struct thread *thread_missing_deadline = NULL;
    list_for_each_entry(th, run_queue, thread_list) {
        if (th->current_deadline <= current_time) {
            if (thread_missing_deadline == NULL)
                thread_missing_deadline = th;
            else if (th->ID < thread_missing_deadline->ID)
                thread_missing_deadline = th;
        }
    }
    return thread_missing_deadline;
}

static int __edf_release_cmp(struct release_queue_entry *a, struct release_queue_entry *b)
{
    if (a->release_time != b->release_time)
        return a->release_time - b->release_time; 
    else
        return a->thrd->ID - b->thrd->ID; 
    //<0 : a優先。 >0: b優先
}

#endif

#ifdef THREAD_SCHEDULER_DM
/* Deadline-Monotonic Scheduling */
static int __dm_thread_cmp(struct thread *a, struct thread *b)
{
    //To DO
    if (a->period != b->period) {
        return a->period - b->period; 
    }
    return a->ID - b->ID;
    //<0 : a優先。 >0: b優先
    
}

struct threads_sched_result schedule_dm(struct threads_sched_args args)
{
    struct threads_sched_result r;

    // first check if there is any thread has missed its current deadline
    // TO DO
    struct thread *missed = __check_deadline_miss(args.run_queue, args.current_time);
    if(missed != NULL){
        r.scheduled_thread_list_member = &missed->thread_list;
        r.allocated_time = 0;
        return r;
    }
    struct thread *least = NULL;
    struct release_queue_entry *replace = NULL;
    struct thread *pos;
    struct release_queue_entry *tmp;

    if(!list_empty(args.run_queue)){
        list_for_each_entry(pos, args.run_queue, thread_list){
            if(least == NULL) least = pos;
            else if(__dm_thread_cmp(least, pos) > 0){
                least = pos;
            }
        }
        r.scheduled_thread_list_member = &least->thread_list;
        if(least != NULL){
            
            list_for_each_entry(tmp, args.release_queue, thread_list) {
                if((replace == NULL || __edf_release_cmp(tmp, replace) < 0) 
                    && tmp->release_time < args.current_time + least->remaining_time
                    && __dm_thread_cmp(least, tmp->thrd) > 0){
                        replace = tmp;
                    }

            }
        }
        if(replace != NULL){
            r.allocated_time = (least->remaining_time > replace->release_time - args.current_time)? (replace->release_time - args.current_time) : least->remaining_time;
        }
        else{
            if(least->current_deadline - args.current_time < least->remaining_time) r.allocated_time = least->current_deadline - args.current_time;
            else r.allocated_time = least->remaining_time;
        }

    }
    else{
        r.scheduled_thread_list_member = args.run_queue;
        r.allocated_time = -1;
        list_for_each_entry(tmp, args.release_queue, thread_list){
            int sleep_time = tmp->release_time - args.current_time;
            if (sleep_time > 0 && (r.allocated_time == -1 || r.allocated_time > sleep_time)) {
                r.allocated_time = sleep_time;
            }
        }
    }


    return r;
}
#endif


#ifdef THREAD_SCHEDULER_EDF_CBS
// EDF with CBS comparation
static int __edf_thread_cmp(struct thread *a, struct thread *b)
{
    // TO DO
    //printf("ID%d %d ID%d %d\n", a->ID, a->current_deadline, b->ID, b->current_deadline);

    if (a->current_deadline != b->current_deadline)
        return a->current_deadline - b->current_deadline; 
    else
        return a->ID - b->ID; 
    //<0 : a優先。 >0: b優先
}


static int __edf_throttle_cmp(struct thread *a, struct thread *b)
{
    // TO DO
    //printf("ID%d %d ID%d %d\n", a->ID, a->current_deadline, b->ID, b->current_deadline);

    if (a->cbs.throttled_arrived_time != b->cbs.throttled_arrived_time)
        return a->cbs.throttled_arrived_time - b->cbs.throttled_arrived_time; 
    else
        return a->ID - b->ID; 
    //<0 : a優先。 >0: b優先
}

//  EDF_CBS scheduler
struct threads_sched_result schedule_edf_cbs(struct threads_sched_args args)
{
    struct threads_sched_result r;
    
    // notify the throttle task
    // TO DO
    struct thread *pos;
    list_for_each_entry(pos, args.run_queue, thread_list){
        if(pos->cbs.is_hard_rt == 0 && pos->cbs.remaining_budget <= 0 && pos->remaining_time >0){
            pos->cbs.is_throttled = 1;
            pos->cbs.throttled_arrived_time = pos->current_deadline;
            pos->cbs.throttle_new_deadline = pos->current_deadline + pos->period;
        }
        if(pos->cbs.is_throttled == 1 && args.current_time >= pos->current_deadline){
            pos->current_deadline += pos->period;
            pos->cbs.remaining_budget = pos->cbs.budget;
            pos->cbs.is_throttled = 0;
            
        }
    }

    // first check if there is any thread has missed its current deadline
    // TO DO

    struct thread *missed = __check_deadline_miss(args.run_queue, args.current_time);
    //if(missed == NULL) printf("NULL\n");
    if(missed != NULL){
        //printf("NNULL\n");
        if(missed->cbs.is_hard_rt == 1){
            r.scheduled_thread_list_member = &missed->thread_list;
            r.allocated_time = 0;
            return r;
        }
        else{
            pos->current_deadline += pos->period;
            pos->cbs.remaining_budget = pos->cbs.budget;
        }  
    }

    //printf("%d\n", least->ID);

    struct thread *least = NULL;
    struct release_queue_entry *tmp;
    struct release_queue_entry *replace = NULL;
    if(!list_empty(args.run_queue)){
        least = NULL;
        int find = 0;
        while(!find){
            list_for_each_entry(pos, args.run_queue, thread_list){
                if(least == NULL && pos->cbs.is_throttled == 0) least = pos;
                else if(pos->cbs.is_throttled == 0 && __edf_thread_cmp(least, pos) > 0){
                    least = pos;
                }
            }
            if(least == NULL){
                r.scheduled_thread_list_member = args.run_queue;
                r.allocated_time = -1;
                struct thread *tmp2 = NULL;
                list_for_each_entry(tmp2, args.run_queue, thread_list){
                    if(tmp2->cbs.is_throttled == 1){
                        int sleep_time = tmp2->cbs.throttled_arrived_time - args.current_time;
                        if(sleep_time > 0 && (r.allocated_time == -1 || r.allocated_time > sleep_time)){
                            r.allocated_time = sleep_time;
                        
                        }
                        
                    }

                    
                }
                return r;
            }
            if(least->cbs.is_hard_rt == 1){
                find = 1;
            }
            else{
                if(least->cbs.remaining_budget * least->period > least->cbs.budget * (least->current_deadline - args.current_time)){
                    least->current_deadline = args.current_time + least->period;
                    least->cbs.remaining_budget = least->cbs.budget;
                }
                else{
                    find = 1;
                }
            }
        }
        

        r.scheduled_thread_list_member = &least->thread_list;
        int do_time;
        if(least->cbs.is_hard_rt == 1){
            if(least->current_deadline - args.current_time < least->remaining_time) do_time = least->current_deadline - args.current_time;
            else do_time = least->remaining_time;
        }
        else{
            if(least->remaining_time > least->cbs.budget) do_time = least->cbs.budget;
            else do_time = least->remaining_time;
        }
        //printf("%d, %d\n", least->ID, do_time);
        struct thread *replace2 = NULL;
        if(least != NULL){
            list_for_each_entry(tmp, args.release_queue, thread_list) {

                if((replace == NULL || __edf_release_cmp(tmp, replace) > 0) 
                    && tmp->release_time < args.current_time + do_time
                    && __edf_thread_cmp(least, tmp->thrd) > 0){
                        replace = tmp;
                    }
            }
            struct thread *pos2 = NULL;
            
            list_for_each_entry(pos2, args.run_queue,thread_list){
                if(pos2->cbs.is_hard_rt == 0 && pos2->cbs.is_throttled == 1){
                    if((replace2 == NULL || __edf_throttle_cmp(pos2, replace2) > 0)
                        && pos2->cbs.throttled_arrived_time < args.current_time + do_time
                        && __edf_thread_cmp(least, pos2) > 0){
                            replace2 = pos2;
                    }
                }   
            }     
        }
        if(replace != NULL && replace2 != NULL){
            if(replace->release_time < replace2->cbs.throttled_arrived_time || (replace->release_time == replace2->cbs.throttled_arrived_time && replace->thrd->ID < replace2->ID)) r.allocated_time = replace->release_time - args.current_time;
            else r.allocated_time = replace2->cbs.throttled_arrived_time - args.current_time;

        }
        else if(replace != NULL){
            r.allocated_time = replace->release_time - args.current_time;
        }
        else if(replace2 != NULL){
            r.allocated_time = replace2->cbs.throttled_arrived_time - args.current_time;
        }
        else{
            r.allocated_time = do_time;
        }
        // if(least->cbs.is_hard_rt == 0){
        //     least->cbs.remaining_budget -= r.allocated_time;
        // }

    }
    else{
        r.scheduled_thread_list_member = args.run_queue;
        r.allocated_time = -1;
        
        list_for_each_entry(tmp, args.release_queue, thread_list){
            int sleep_time = tmp->release_time - args.current_time;
            if (sleep_time > 0 && (r.allocated_time == -1 || r.allocated_time > sleep_time)) {
                r.allocated_time = sleep_time;
            }
        }
    }



    // handle the case where run queue is empty
    // TO DO

    return r;
}
#endif