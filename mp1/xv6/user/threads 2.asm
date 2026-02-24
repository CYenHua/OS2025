
user/_threads:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <get_current_thread>:

//the below 2 jmp buffer will be used for main function and thread context switching
static jmp_buf env_st; 
static jmp_buf env_tmp;  

struct thread *get_current_thread() {
   0:	1141                	addi	sp,sp,-16
   2:	e422                	sd	s0,8(sp)
   4:	0800                	addi	s0,sp,16
    return current_thread;
}
   6:	00001517          	auipc	a0,0x1
   a:	bd253503          	ld	a0,-1070(a0) # bd8 <current_thread>
   e:	6422                	ld	s0,8(sp)
  10:	0141                	addi	sp,sp,16
  12:	8082                	ret

0000000000000014 <thread_create>:

struct thread *thread_create(void (*f)(void *), void *arg){
  14:	7179                	addi	sp,sp,-48
  16:	f406                	sd	ra,40(sp)
  18:	f022                	sd	s0,32(sp)
  1a:	ec26                	sd	s1,24(sp)
  1c:	e84a                	sd	s2,16(sp)
  1e:	e44e                	sd	s3,8(sp)
  20:	1800                	addi	s0,sp,48
  22:	89aa                	mv	s3,a0
  24:	892e                	mv	s2,a1
    struct thread *t = (struct thread*) malloc(sizeof(struct thread));
  26:	13800513          	li	a0,312
  2a:	00001097          	auipc	ra,0x1
  2e:	a2e080e7          	jalr	-1490(ra) # a58 <malloc>
  32:	84aa                	mv	s1,a0
    unsigned long new_stack_p;
    unsigned long new_stack;
    new_stack = (unsigned long) malloc(sizeof(unsigned long)*0x100);
  34:	6505                	lui	a0,0x1
  36:	80050513          	addi	a0,a0,-2048 # 800 <vprintf+0x72>
  3a:	00001097          	auipc	ra,0x1
  3e:	a1e080e7          	jalr	-1506(ra) # a58 <malloc>
    new_stack_p = new_stack +0x100*8-0x2*8;
    t->fp = f; 
  42:	0134b023          	sd	s3,0(s1)
    t->arg = arg;
  46:	0124b423          	sd	s2,8(s1)
    t->ID  = id;
  4a:	00001717          	auipc	a4,0x1
  4e:	b8a70713          	addi	a4,a4,-1142 # bd4 <id>
  52:	431c                	lw	a5,0(a4)
  54:	08f4aa23          	sw	a5,148(s1)
    t->buf_set = 0;
  58:	0804a823          	sw	zero,144(s1)
    t->stack = (void*) new_stack; //points to the beginning of allocated stack memory for the thread.
  5c:	e888                	sd	a0,16(s1)
    new_stack_p = new_stack +0x100*8-0x2*8;
  5e:	7f050513          	addi	a0,a0,2032
    t->stack_p = (void*) new_stack_p; //points to the current execution part of the thread.
  62:	ec88                	sd	a0,24(s1)
    id++;
  64:	2785                	addiw	a5,a5,1
  66:	c31c                	sw	a5,0(a4)

    // part 2
    t->suspended = 0;
  68:	0a04ae23          	sw	zero,188(s1)
    t->sig_handler[0] = NULL_FUNC;
  6c:	57fd                	li	a5,-1
  6e:	f4dc                	sd	a5,168(s1)
    t->sig_handler[1] = NULL_FUNC;
  70:	f8dc                	sd	a5,176(s1)
    t->signo = -1;
  72:	0af4ac23          	sw	a5,184(s1)
    t->handler_buf_set = 0;
  76:	1204a823          	sw	zero,304(s1)
    return t;
}
  7a:	8526                	mv	a0,s1
  7c:	70a2                	ld	ra,40(sp)
  7e:	7402                	ld	s0,32(sp)
  80:	64e2                	ld	s1,24(sp)
  82:	6942                	ld	s2,16(sp)
  84:	69a2                	ld	s3,8(sp)
  86:	6145                	addi	sp,sp,48
  88:	8082                	ret

000000000000008a <thread_add_runqueue>:


void thread_add_runqueue(struct thread *t){
  8a:	1141                	addi	sp,sp,-16
  8c:	e422                	sd	s0,8(sp)
  8e:	0800                	addi	s0,sp,16
    if(current_thread == NULL){
  90:	00001797          	auipc	a5,0x1
  94:	b487b783          	ld	a5,-1208(a5) # bd8 <current_thread>
  98:	cf91                	beqz	a5,b4 <thread_add_runqueue+0x2a>
        current_thread = t;
        current_thread->next = current_thread;
        current_thread->previous = current_thread;
    }else{
        t->sig_handler[0] = current_thread->sig_handler[0];
  9a:	77d8                	ld	a4,168(a5)
  9c:	f558                	sd	a4,168(a0)
        t->sig_handler[1] = current_thread->sig_handler[1];
  9e:	7bd8                	ld	a4,176(a5)
  a0:	f958                	sd	a4,176(a0)
        t->previous = current_thread->previous;
  a2:	6fd8                	ld	a4,152(a5)
  a4:	ed58                	sd	a4,152(a0)
        t->next = current_thread;
  a6:	f15c                	sd	a5,160(a0)
        current_thread->previous->next = t;
  a8:	6fd8                	ld	a4,152(a5)
  aa:	f348                	sd	a0,160(a4)
        current_thread->previous = t;
  ac:	efc8                	sd	a0,152(a5)
    }
}
  ae:	6422                	ld	s0,8(sp)
  b0:	0141                	addi	sp,sp,16
  b2:	8082                	ret
        current_thread = t;
  b4:	00001797          	auipc	a5,0x1
  b8:	b2a7b223          	sd	a0,-1244(a5) # bd8 <current_thread>
        current_thread->next = current_thread;
  bc:	f148                	sd	a0,160(a0)
        current_thread->previous = current_thread;
  be:	ed48                	sd	a0,152(a0)
  c0:	b7fd                	j	ae <thread_add_runqueue+0x24>

00000000000000c2 <schedule>:
        longjmp(current_thread->env, 1);
    }  
}

//schedule will follow the rule of FIFO
void schedule(void){
  c2:	1141                	addi	sp,sp,-16
  c4:	e422                	sd	s0,8(sp)
  c6:	0800                	addi	s0,sp,16
    current_thread = current_thread->next;
  c8:	00001717          	auipc	a4,0x1
  cc:	b1070713          	addi	a4,a4,-1264 # bd8 <current_thread>
  d0:	631c                	ld	a5,0(a4)
  d2:	73dc                	ld	a5,160(a5)
  d4:	e31c                	sd	a5,0(a4)
    //Part 2: TO DO
    while(current_thread->suspended) { // suspended
  d6:	0bc7a703          	lw	a4,188(a5)
  da:	cb09                	beqz	a4,ec <schedule+0x2a>
        current_thread = current_thread->next;
  dc:	73dc                	ld	a5,160(a5)
    while(current_thread->suspended) { // suspended
  de:	0bc7a703          	lw	a4,188(a5)
  e2:	ff6d                	bnez	a4,dc <schedule+0x1a>
  e4:	00001717          	auipc	a4,0x1
  e8:	aef73a23          	sd	a5,-1292(a4) # bd8 <current_thread>
    };
    
}
  ec:	6422                	ld	s0,8(sp)
  ee:	0141                	addi	sp,sp,16
  f0:	8082                	ret

00000000000000f2 <thread_exit>:

void thread_exit(void){
  f2:	1101                	addi	sp,sp,-32
  f4:	ec06                	sd	ra,24(sp)
  f6:	e822                	sd	s0,16(sp)
  f8:	e426                	sd	s1,8(sp)
  fa:	1000                	addi	s0,sp,32
    if(current_thread->next != current_thread){
  fc:	00001497          	auipc	s1,0x1
 100:	adc4b483          	ld	s1,-1316(s1) # bd8 <current_thread>
 104:	70dc                	ld	a5,160(s1)
 106:	02f48e63          	beq	s1,a5,142 <thread_exit+0x50>
        //TO DO
        //printf("debug\n");
        struct thread *tmp = current_thread;
        current_thread->previous->next = current_thread->next;
 10a:	6cd8                	ld	a4,152(s1)
 10c:	f35c                	sd	a5,160(a4)
        current_thread->next->previous = current_thread->previous;
 10e:	6cd8                	ld	a4,152(s1)
 110:	efd8                	sd	a4,152(a5)
        current_thread = current_thread->next;
 112:	70dc                	ld	a5,160(s1)
 114:	00001717          	auipc	a4,0x1
 118:	acf73223          	sd	a5,-1340(a4) # bd8 <current_thread>
        free(tmp->stack);
 11c:	6888                	ld	a0,16(s1)
 11e:	00001097          	auipc	ra,0x1
 122:	8b2080e7          	jalr	-1870(ra) # 9d0 <free>
        free(tmp);
 126:	8526                	mv	a0,s1
 128:	00001097          	auipc	ra,0x1
 12c:	8a8080e7          	jalr	-1880(ra) # 9d0 <free>
        dispatch(); 
 130:	00000097          	auipc	ra,0x0
 134:	040080e7          	jalr	64(ra) # 170 <dispatch>
    else{
        free(current_thread->stack);
        free(current_thread);
        longjmp(env_st, 1);
    }
}
 138:	60e2                	ld	ra,24(sp)
 13a:	6442                	ld	s0,16(sp)
 13c:	64a2                	ld	s1,8(sp)
 13e:	6105                	addi	sp,sp,32
 140:	8082                	ret
        free(current_thread->stack);
 142:	6888                	ld	a0,16(s1)
 144:	00001097          	auipc	ra,0x1
 148:	88c080e7          	jalr	-1908(ra) # 9d0 <free>
        free(current_thread);
 14c:	00001517          	auipc	a0,0x1
 150:	a8c53503          	ld	a0,-1396(a0) # bd8 <current_thread>
 154:	00001097          	auipc	ra,0x1
 158:	87c080e7          	jalr	-1924(ra) # 9d0 <free>
        longjmp(env_st, 1);
 15c:	4585                	li	a1,1
 15e:	00001517          	auipc	a0,0x1
 162:	a8a50513          	addi	a0,a0,-1398 # be8 <env_st>
 166:	00001097          	auipc	ra,0x1
 16a:	a0e080e7          	jalr	-1522(ra) # b74 <longjmp>
}
 16e:	b7e9                	j	138 <thread_exit+0x46>

0000000000000170 <dispatch>:
void dispatch(void){
 170:	7179                	addi	sp,sp,-48
 172:	f406                	sd	ra,40(sp)
 174:	f022                	sd	s0,32(sp)
 176:	ec26                	sd	s1,24(sp)
 178:	1800                	addi	s0,sp,48
    while(current_thread->suspended) { // suspended
 17a:	00001517          	auipc	a0,0x1
 17e:	a5e53503          	ld	a0,-1442(a0) # bd8 <current_thread>
 182:	0bc52783          	lw	a5,188(a0)
 186:	cb89                	beqz	a5,198 <dispatch+0x28>
        current_thread = current_thread->next;
 188:	7148                	ld	a0,160(a0)
    while(current_thread->suspended) { // suspended
 18a:	0bc52783          	lw	a5,188(a0)
 18e:	ffed                	bnez	a5,188 <dispatch+0x18>
 190:	00001797          	auipc	a5,0x1
 194:	a4a7b423          	sd	a0,-1464(a5) # bd8 <current_thread>
    if(current_thread->signo != -1){ //有signal
 198:	0b852783          	lw	a5,184(a0)
 19c:	873e                	mv	a4,a5
 19e:	fcf43c23          	sd	a5,-40(s0)
 1a2:	57fd                	li	a5,-1
 1a4:	04f70a63          	beq	a4,a5,1f8 <dispatch+0x88>
        if(current_thread->sig_handler[signo] != NULL_FUNC){
 1a8:	01470793          	addi	a5,a4,20
 1ac:	078e                	slli	a5,a5,0x3
 1ae:	97aa                	add	a5,a5,a0
 1b0:	6798                	ld	a4,8(a5)
 1b2:	57fd                	li	a5,-1
 1b4:	0af70763          	beq	a4,a5,262 <dispatch+0xf2>
            if(current_thread->handler_buf_set == 0){
 1b8:	13052783          	lw	a5,304(a0)
 1bc:	ebd9                	bnez	a5,252 <dispatch+0xe2>
                current_thread->handler_buf_set = 1;
 1be:	4785                	li	a5,1
 1c0:	12f52823          	sw	a5,304(a0)
                if(setjmp(current_thread->handler_env) == 0){
 1c4:	0c050513          	addi	a0,a0,192
 1c8:	00001097          	auipc	ra,0x1
 1cc:	974080e7          	jalr	-1676(ra) # b3c <setjmp>
 1d0:	c135                	beqz	a0,234 <dispatch+0xc4>
                current_thread->sig_handler[signo](signo);
 1d2:	00001497          	auipc	s1,0x1
 1d6:	a0648493          	addi	s1,s1,-1530 # bd8 <current_thread>
 1da:	609c                	ld	a5,0(s1)
 1dc:	fd843503          	ld	a0,-40(s0)
 1e0:	01450713          	addi	a4,a0,20
 1e4:	070e                	slli	a4,a4,0x3
 1e6:	97ba                	add	a5,a5,a4
 1e8:	679c                	ld	a5,8(a5)
 1ea:	9782                	jalr	a5
                current_thread->signo = -1;
 1ec:	609c                	ld	a5,0(s1)
 1ee:	577d                	li	a4,-1
 1f0:	0ae7ac23          	sw	a4,184(a5)
                current_thread->handler_buf_set = 0;
 1f4:	1207a823          	sw	zero,304(a5)
    if(current_thread->buf_set == 0){
 1f8:	00001517          	auipc	a0,0x1
 1fc:	9e053503          	ld	a0,-1568(a0) # bd8 <current_thread>
 200:	09052783          	lw	a5,144(a0)
 204:	e7c9                	bnez	a5,28e <dispatch+0x11e>
        if(setjmp(current_thread->env) == 0){
 206:	02050513          	addi	a0,a0,32
 20a:	00001097          	auipc	ra,0x1
 20e:	932080e7          	jalr	-1742(ra) # b3c <setjmp>
 212:	cd29                	beqz	a0,26c <dispatch+0xfc>
        current_thread->fp(current_thread->arg);
 214:	00001797          	auipc	a5,0x1
 218:	9c47b783          	ld	a5,-1596(a5) # bd8 <current_thread>
 21c:	6398                	ld	a4,0(a5)
 21e:	6788                	ld	a0,8(a5)
 220:	9702                	jalr	a4
        thread_exit();
 222:	00000097          	auipc	ra,0x0
 226:	ed0080e7          	jalr	-304(ra) # f2 <thread_exit>
}
 22a:	70a2                	ld	ra,40(sp)
 22c:	7402                	ld	s0,32(sp)
 22e:	64e2                	ld	s1,24(sp)
 230:	6145                	addi	sp,sp,48
 232:	8082                	ret
                    current_thread->handler_env->sp = (unsigned long)current_thread->stack_p;
 234:	00001517          	auipc	a0,0x1
 238:	9a453503          	ld	a0,-1628(a0) # bd8 <current_thread>
 23c:	6d1c                	ld	a5,24(a0)
 23e:	12f53423          	sd	a5,296(a0)
                    longjmp(current_thread->handler_env, 1);
 242:	4585                	li	a1,1
 244:	0c050513          	addi	a0,a0,192
 248:	00001097          	auipc	ra,0x1
 24c:	92c080e7          	jalr	-1748(ra) # b74 <longjmp>
 250:	b749                	j	1d2 <dispatch+0x62>
                longjmp(current_thread->handler_env, 1);
 252:	4585                	li	a1,1
 254:	0c050513          	addi	a0,a0,192
 258:	00001097          	auipc	ra,0x1
 25c:	91c080e7          	jalr	-1764(ra) # b74 <longjmp>
 260:	bf61                	j	1f8 <dispatch+0x88>
            thread_exit();
 262:	00000097          	auipc	ra,0x0
 266:	e90080e7          	jalr	-368(ra) # f2 <thread_exit>
 26a:	b779                	j	1f8 <dispatch+0x88>
            current_thread->env->sp = (unsigned long)current_thread->stack_p;
 26c:	00001517          	auipc	a0,0x1
 270:	96c53503          	ld	a0,-1684(a0) # bd8 <current_thread>
 274:	6d1c                	ld	a5,24(a0)
 276:	e55c                	sd	a5,136(a0)
            current_thread->buf_set = 1;
 278:	4785                	li	a5,1
 27a:	08f52823          	sw	a5,144(a0)
            longjmp(current_thread->env, 1);
 27e:	4585                	li	a1,1
 280:	02050513          	addi	a0,a0,32
 284:	00001097          	auipc	ra,0x1
 288:	8f0080e7          	jalr	-1808(ra) # b74 <longjmp>
 28c:	b761                	j	214 <dispatch+0xa4>
        longjmp(current_thread->env, 1);
 28e:	4585                	li	a1,1
 290:	02050513          	addi	a0,a0,32
 294:	00001097          	auipc	ra,0x1
 298:	8e0080e7          	jalr	-1824(ra) # b74 <longjmp>
}
 29c:	b779                	j	22a <dispatch+0xba>

000000000000029e <thread_yield>:
void thread_yield(void){
 29e:	1141                	addi	sp,sp,-16
 2a0:	e406                	sd	ra,8(sp)
 2a2:	e022                	sd	s0,0(sp)
 2a4:	0800                	addi	s0,sp,16
    setjmp(env_tmp);
 2a6:	00001517          	auipc	a0,0x1
 2aa:	9b250513          	addi	a0,a0,-1614 # c58 <env_tmp>
 2ae:	00001097          	auipc	ra,0x1
 2b2:	88e080e7          	jalr	-1906(ra) # b3c <setjmp>
    current_thread->stack_p = (void*)env_tmp->sp;
 2b6:	00001517          	auipc	a0,0x1
 2ba:	92253503          	ld	a0,-1758(a0) # bd8 <current_thread>
 2be:	00001797          	auipc	a5,0x1
 2c2:	a027b783          	ld	a5,-1534(a5) # cc0 <env_tmp+0x68>
 2c6:	ed1c                	sd	a5,24(a0)
    if(current_thread->signo != -1){
 2c8:	0b852703          	lw	a4,184(a0)
 2cc:	57fd                	li	a5,-1
 2ce:	02f70563          	beq	a4,a5,2f8 <thread_yield+0x5a>
        if(setjmp(current_thread->handler_env) != 0){
 2d2:	0c050513          	addi	a0,a0,192
 2d6:	00001097          	auipc	ra,0x1
 2da:	866080e7          	jalr	-1946(ra) # b3c <setjmp>
 2de:	e909                	bnez	a0,2f0 <thread_yield+0x52>
    schedule();
 2e0:	00000097          	auipc	ra,0x0
 2e4:	de2080e7          	jalr	-542(ra) # c2 <schedule>
    dispatch();
 2e8:	00000097          	auipc	ra,0x0
 2ec:	e88080e7          	jalr	-376(ra) # 170 <dispatch>
}
 2f0:	60a2                	ld	ra,8(sp)
 2f2:	6402                	ld	s0,0(sp)
 2f4:	0141                	addi	sp,sp,16
 2f6:	8082                	ret
        if(setjmp(current_thread->env) != 0){
 2f8:	02050513          	addi	a0,a0,32
 2fc:	00001097          	auipc	ra,0x1
 300:	840080e7          	jalr	-1984(ra) # b3c <setjmp>
 304:	dd71                	beqz	a0,2e0 <thread_yield+0x42>
 306:	b7ed                	j	2f0 <thread_yield+0x52>

0000000000000308 <thread_start_threading>:
void thread_start_threading(void){
 308:	1101                	addi	sp,sp,-32
 30a:	ec06                	sd	ra,24(sp)
 30c:	e822                	sd	s0,16(sp)
 30e:	e426                	sd	s1,8(sp)
 310:	1000                	addi	s0,sp,32
    //TO DO
    if(setjmp(env_st) == 0){
 312:	00001517          	auipc	a0,0x1
 316:	8d650513          	addi	a0,a0,-1834 # be8 <env_st>
 31a:	00001097          	auipc	ra,0x1
 31e:	822080e7          	jalr	-2014(ra) # b3c <setjmp>
        while(current_thread != NULL){
 322:	00001497          	auipc	s1,0x1
 326:	8b648493          	addi	s1,s1,-1866 # bd8 <current_thread>
    if(setjmp(env_st) == 0){
 32a:	c511                	beqz	a0,336 <thread_start_threading+0x2e>
            dispatch();
        }
    }
    return;
}
 32c:	60e2                	ld	ra,24(sp)
 32e:	6442                	ld	s0,16(sp)
 330:	64a2                	ld	s1,8(sp)
 332:	6105                	addi	sp,sp,32
 334:	8082                	ret
        while(current_thread != NULL){
 336:	609c                	ld	a5,0(s1)
 338:	dbf5                	beqz	a5,32c <thread_start_threading+0x24>
            dispatch();
 33a:	00000097          	auipc	ra,0x0
 33e:	e36080e7          	jalr	-458(ra) # 170 <dispatch>
 342:	bfd5                	j	336 <thread_start_threading+0x2e>

0000000000000344 <thread_register_handler>:

//PART 2
void thread_register_handler(int signo, void (*handler)(int)){
 344:	1141                	addi	sp,sp,-16
 346:	e422                	sd	s0,8(sp)
 348:	0800                	addi	s0,sp,16
    current_thread->sig_handler[signo] = handler;
 34a:	0551                	addi	a0,a0,20
 34c:	050e                	slli	a0,a0,0x3
 34e:	00001797          	auipc	a5,0x1
 352:	88a7b783          	ld	a5,-1910(a5) # bd8 <current_thread>
 356:	953e                	add	a0,a0,a5
 358:	e50c                	sd	a1,8(a0)
}
 35a:	6422                	ld	s0,8(sp)
 35c:	0141                	addi	sp,sp,16
 35e:	8082                	ret

0000000000000360 <thread_kill>:

void thread_kill(struct thread *t, int signo){
 360:	1141                	addi	sp,sp,-16
 362:	e422                	sd	s0,8(sp)
 364:	0800                	addi	s0,sp,16
    //TO DO
     t->signo = signo;
 366:	0ab52c23          	sw	a1,184(a0)
        if(t->sig_handler[signo] == NULL_FUNC){
            thread_exit();
        }
     }*/
    
}
 36a:	6422                	ld	s0,8(sp)
 36c:	0141                	addi	sp,sp,16
 36e:	8082                	ret

0000000000000370 <thread_suspend>:

void thread_suspend(struct thread *t) {
    //TO DO
    t->suspended = 1;
 370:	4785                	li	a5,1
 372:	0af52e23          	sw	a5,188(a0)
    if(current_thread == t){
 376:	00001797          	auipc	a5,0x1
 37a:	8627b783          	ld	a5,-1950(a5) # bd8 <current_thread>
 37e:	00a78363          	beq	a5,a0,384 <thread_suspend+0x14>
 382:	8082                	ret
void thread_suspend(struct thread *t) {
 384:	1141                	addi	sp,sp,-16
 386:	e406                	sd	ra,8(sp)
 388:	e022                	sd	s0,0(sp)
 38a:	0800                	addi	s0,sp,16
        thread_yield();
 38c:	00000097          	auipc	ra,0x0
 390:	f12080e7          	jalr	-238(ra) # 29e <thread_yield>
    }
}
 394:	60a2                	ld	ra,8(sp)
 396:	6402                	ld	s0,0(sp)
 398:	0141                	addi	sp,sp,16
 39a:	8082                	ret

000000000000039c <thread_resume>:

void thread_resume(struct thread *t) {
 39c:	1141                	addi	sp,sp,-16
 39e:	e422                	sd	s0,8(sp)
 3a0:	0800                	addi	s0,sp,16
    //TO DO
    t->suspended = 0;
 3a2:	0a052e23          	sw	zero,188(a0)
}
 3a6:	6422                	ld	s0,8(sp)
 3a8:	0141                	addi	sp,sp,16
 3aa:	8082                	ret

00000000000003ac <strcpy>:
#include "kernel/fcntl.h"
#include "user/user.h"

char*
strcpy(char *s, const char *t)
{
 3ac:	1141                	addi	sp,sp,-16
 3ae:	e422                	sd	s0,8(sp)
 3b0:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while((*s++ = *t++) != 0)
 3b2:	87aa                	mv	a5,a0
 3b4:	0585                	addi	a1,a1,1
 3b6:	0785                	addi	a5,a5,1
 3b8:	fff5c703          	lbu	a4,-1(a1)
 3bc:	fee78fa3          	sb	a4,-1(a5)
 3c0:	fb75                	bnez	a4,3b4 <strcpy+0x8>
    ;
  return os;
}
 3c2:	6422                	ld	s0,8(sp)
 3c4:	0141                	addi	sp,sp,16
 3c6:	8082                	ret

00000000000003c8 <strcmp>:

int
strcmp(const char *p, const char *q)
{
 3c8:	1141                	addi	sp,sp,-16
 3ca:	e422                	sd	s0,8(sp)
 3cc:	0800                	addi	s0,sp,16
  while(*p && *p == *q)
 3ce:	00054783          	lbu	a5,0(a0)
 3d2:	cb91                	beqz	a5,3e6 <strcmp+0x1e>
 3d4:	0005c703          	lbu	a4,0(a1)
 3d8:	00f71763          	bne	a4,a5,3e6 <strcmp+0x1e>
    p++, q++;
 3dc:	0505                	addi	a0,a0,1
 3de:	0585                	addi	a1,a1,1
  while(*p && *p == *q)
 3e0:	00054783          	lbu	a5,0(a0)
 3e4:	fbe5                	bnez	a5,3d4 <strcmp+0xc>
  return (uchar)*p - (uchar)*q;
 3e6:	0005c503          	lbu	a0,0(a1)
}
 3ea:	40a7853b          	subw	a0,a5,a0
 3ee:	6422                	ld	s0,8(sp)
 3f0:	0141                	addi	sp,sp,16
 3f2:	8082                	ret

00000000000003f4 <strlen>:

uint
strlen(const char *s)
{
 3f4:	1141                	addi	sp,sp,-16
 3f6:	e422                	sd	s0,8(sp)
 3f8:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
 3fa:	00054783          	lbu	a5,0(a0)
 3fe:	cf91                	beqz	a5,41a <strlen+0x26>
 400:	0505                	addi	a0,a0,1
 402:	87aa                	mv	a5,a0
 404:	4685                	li	a3,1
 406:	9e89                	subw	a3,a3,a0
 408:	00f6853b          	addw	a0,a3,a5
 40c:	0785                	addi	a5,a5,1
 40e:	fff7c703          	lbu	a4,-1(a5)
 412:	fb7d                	bnez	a4,408 <strlen+0x14>
    ;
  return n;
}
 414:	6422                	ld	s0,8(sp)
 416:	0141                	addi	sp,sp,16
 418:	8082                	ret
  for(n = 0; s[n]; n++)
 41a:	4501                	li	a0,0
 41c:	bfe5                	j	414 <strlen+0x20>

000000000000041e <memset>:

void*
memset(void *dst, int c, uint n)
{
 41e:	1141                	addi	sp,sp,-16
 420:	e422                	sd	s0,8(sp)
 422:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
 424:	ce09                	beqz	a2,43e <memset+0x20>
 426:	87aa                	mv	a5,a0
 428:	fff6071b          	addiw	a4,a2,-1
 42c:	1702                	slli	a4,a4,0x20
 42e:	9301                	srli	a4,a4,0x20
 430:	0705                	addi	a4,a4,1
 432:	972a                	add	a4,a4,a0
    cdst[i] = c;
 434:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
 438:	0785                	addi	a5,a5,1
 43a:	fee79de3          	bne	a5,a4,434 <memset+0x16>
  }
  return dst;
}
 43e:	6422                	ld	s0,8(sp)
 440:	0141                	addi	sp,sp,16
 442:	8082                	ret

0000000000000444 <strchr>:

char*
strchr(const char *s, char c)
{
 444:	1141                	addi	sp,sp,-16
 446:	e422                	sd	s0,8(sp)
 448:	0800                	addi	s0,sp,16
  for(; *s; s++)
 44a:	00054783          	lbu	a5,0(a0)
 44e:	cb99                	beqz	a5,464 <strchr+0x20>
    if(*s == c)
 450:	00f58763          	beq	a1,a5,45e <strchr+0x1a>
  for(; *s; s++)
 454:	0505                	addi	a0,a0,1
 456:	00054783          	lbu	a5,0(a0)
 45a:	fbfd                	bnez	a5,450 <strchr+0xc>
      return (char*)s;
  return 0;
 45c:	4501                	li	a0,0
}
 45e:	6422                	ld	s0,8(sp)
 460:	0141                	addi	sp,sp,16
 462:	8082                	ret
  return 0;
 464:	4501                	li	a0,0
 466:	bfe5                	j	45e <strchr+0x1a>

0000000000000468 <gets>:

char*
gets(char *buf, int max)
{
 468:	711d                	addi	sp,sp,-96
 46a:	ec86                	sd	ra,88(sp)
 46c:	e8a2                	sd	s0,80(sp)
 46e:	e4a6                	sd	s1,72(sp)
 470:	e0ca                	sd	s2,64(sp)
 472:	fc4e                	sd	s3,56(sp)
 474:	f852                	sd	s4,48(sp)
 476:	f456                	sd	s5,40(sp)
 478:	f05a                	sd	s6,32(sp)
 47a:	ec5e                	sd	s7,24(sp)
 47c:	1080                	addi	s0,sp,96
 47e:	8baa                	mv	s7,a0
 480:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for(i=0; i+1 < max; ){
 482:	892a                	mv	s2,a0
 484:	4481                	li	s1,0
    cc = read(0, &c, 1);
    if(cc < 1)
      break;
    buf[i++] = c;
    if(c == '\n' || c == '\r')
 486:	4aa9                	li	s5,10
 488:	4b35                	li	s6,13
  for(i=0; i+1 < max; ){
 48a:	89a6                	mv	s3,s1
 48c:	2485                	addiw	s1,s1,1
 48e:	0344d863          	bge	s1,s4,4be <gets+0x56>
    cc = read(0, &c, 1);
 492:	4605                	li	a2,1
 494:	faf40593          	addi	a1,s0,-81
 498:	4501                	li	a0,0
 49a:	00000097          	auipc	ra,0x0
 49e:	1a0080e7          	jalr	416(ra) # 63a <read>
    if(cc < 1)
 4a2:	00a05e63          	blez	a0,4be <gets+0x56>
    buf[i++] = c;
 4a6:	faf44783          	lbu	a5,-81(s0)
 4aa:	00f90023          	sb	a5,0(s2)
    if(c == '\n' || c == '\r')
 4ae:	01578763          	beq	a5,s5,4bc <gets+0x54>
 4b2:	0905                	addi	s2,s2,1
 4b4:	fd679be3          	bne	a5,s6,48a <gets+0x22>
  for(i=0; i+1 < max; ){
 4b8:	89a6                	mv	s3,s1
 4ba:	a011                	j	4be <gets+0x56>
 4bc:	89a6                	mv	s3,s1
      break;
  }
  buf[i] = '\0';
 4be:	99de                	add	s3,s3,s7
 4c0:	00098023          	sb	zero,0(s3)
  return buf;
}
 4c4:	855e                	mv	a0,s7
 4c6:	60e6                	ld	ra,88(sp)
 4c8:	6446                	ld	s0,80(sp)
 4ca:	64a6                	ld	s1,72(sp)
 4cc:	6906                	ld	s2,64(sp)
 4ce:	79e2                	ld	s3,56(sp)
 4d0:	7a42                	ld	s4,48(sp)
 4d2:	7aa2                	ld	s5,40(sp)
 4d4:	7b02                	ld	s6,32(sp)
 4d6:	6be2                	ld	s7,24(sp)
 4d8:	6125                	addi	sp,sp,96
 4da:	8082                	ret

00000000000004dc <stat>:

int
stat(const char *n, struct stat *st)
{
 4dc:	1101                	addi	sp,sp,-32
 4de:	ec06                	sd	ra,24(sp)
 4e0:	e822                	sd	s0,16(sp)
 4e2:	e426                	sd	s1,8(sp)
 4e4:	e04a                	sd	s2,0(sp)
 4e6:	1000                	addi	s0,sp,32
 4e8:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
 4ea:	4581                	li	a1,0
 4ec:	00000097          	auipc	ra,0x0
 4f0:	176080e7          	jalr	374(ra) # 662 <open>
  if(fd < 0)
 4f4:	02054563          	bltz	a0,51e <stat+0x42>
 4f8:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
 4fa:	85ca                	mv	a1,s2
 4fc:	00000097          	auipc	ra,0x0
 500:	17e080e7          	jalr	382(ra) # 67a <fstat>
 504:	892a                	mv	s2,a0
  close(fd);
 506:	8526                	mv	a0,s1
 508:	00000097          	auipc	ra,0x0
 50c:	142080e7          	jalr	322(ra) # 64a <close>
  return r;
}
 510:	854a                	mv	a0,s2
 512:	60e2                	ld	ra,24(sp)
 514:	6442                	ld	s0,16(sp)
 516:	64a2                	ld	s1,8(sp)
 518:	6902                	ld	s2,0(sp)
 51a:	6105                	addi	sp,sp,32
 51c:	8082                	ret
    return -1;
 51e:	597d                	li	s2,-1
 520:	bfc5                	j	510 <stat+0x34>

0000000000000522 <atoi>:

int
atoi(const char *s)
{
 522:	1141                	addi	sp,sp,-16
 524:	e422                	sd	s0,8(sp)
 526:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while('0' <= *s && *s <= '9')
 528:	00054603          	lbu	a2,0(a0)
 52c:	fd06079b          	addiw	a5,a2,-48
 530:	0ff7f793          	andi	a5,a5,255
 534:	4725                	li	a4,9
 536:	02f76963          	bltu	a4,a5,568 <atoi+0x46>
 53a:	86aa                	mv	a3,a0
  n = 0;
 53c:	4501                	li	a0,0
  while('0' <= *s && *s <= '9')
 53e:	45a5                	li	a1,9
    n = n*10 + *s++ - '0';
 540:	0685                	addi	a3,a3,1
 542:	0025179b          	slliw	a5,a0,0x2
 546:	9fa9                	addw	a5,a5,a0
 548:	0017979b          	slliw	a5,a5,0x1
 54c:	9fb1                	addw	a5,a5,a2
 54e:	fd07851b          	addiw	a0,a5,-48
  while('0' <= *s && *s <= '9')
 552:	0006c603          	lbu	a2,0(a3)
 556:	fd06071b          	addiw	a4,a2,-48
 55a:	0ff77713          	andi	a4,a4,255
 55e:	fee5f1e3          	bgeu	a1,a4,540 <atoi+0x1e>
  return n;
}
 562:	6422                	ld	s0,8(sp)
 564:	0141                	addi	sp,sp,16
 566:	8082                	ret
  n = 0;
 568:	4501                	li	a0,0
 56a:	bfe5                	j	562 <atoi+0x40>

000000000000056c <memmove>:

void*
memmove(void *vdst, const void *vsrc, int n)
{
 56c:	1141                	addi	sp,sp,-16
 56e:	e422                	sd	s0,8(sp)
 570:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
 572:	02b57663          	bgeu	a0,a1,59e <memmove+0x32>
    while(n-- > 0)
 576:	02c05163          	blez	a2,598 <memmove+0x2c>
 57a:	fff6079b          	addiw	a5,a2,-1
 57e:	1782                	slli	a5,a5,0x20
 580:	9381                	srli	a5,a5,0x20
 582:	0785                	addi	a5,a5,1
 584:	97aa                	add	a5,a5,a0
  dst = vdst;
 586:	872a                	mv	a4,a0
      *dst++ = *src++;
 588:	0585                	addi	a1,a1,1
 58a:	0705                	addi	a4,a4,1
 58c:	fff5c683          	lbu	a3,-1(a1)
 590:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
 594:	fee79ae3          	bne	a5,a4,588 <memmove+0x1c>
    src += n;
    while(n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
 598:	6422                	ld	s0,8(sp)
 59a:	0141                	addi	sp,sp,16
 59c:	8082                	ret
    dst += n;
 59e:	00c50733          	add	a4,a0,a2
    src += n;
 5a2:	95b2                	add	a1,a1,a2
    while(n-- > 0)
 5a4:	fec05ae3          	blez	a2,598 <memmove+0x2c>
 5a8:	fff6079b          	addiw	a5,a2,-1
 5ac:	1782                	slli	a5,a5,0x20
 5ae:	9381                	srli	a5,a5,0x20
 5b0:	fff7c793          	not	a5,a5
 5b4:	97ba                	add	a5,a5,a4
      *--dst = *--src;
 5b6:	15fd                	addi	a1,a1,-1
 5b8:	177d                	addi	a4,a4,-1
 5ba:	0005c683          	lbu	a3,0(a1)
 5be:	00d70023          	sb	a3,0(a4)
    while(n-- > 0)
 5c2:	fee79ae3          	bne	a5,a4,5b6 <memmove+0x4a>
 5c6:	bfc9                	j	598 <memmove+0x2c>

00000000000005c8 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
 5c8:	1141                	addi	sp,sp,-16
 5ca:	e422                	sd	s0,8(sp)
 5cc:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
 5ce:	ca05                	beqz	a2,5fe <memcmp+0x36>
 5d0:	fff6069b          	addiw	a3,a2,-1
 5d4:	1682                	slli	a3,a3,0x20
 5d6:	9281                	srli	a3,a3,0x20
 5d8:	0685                	addi	a3,a3,1
 5da:	96aa                	add	a3,a3,a0
    if (*p1 != *p2) {
 5dc:	00054783          	lbu	a5,0(a0)
 5e0:	0005c703          	lbu	a4,0(a1)
 5e4:	00e79863          	bne	a5,a4,5f4 <memcmp+0x2c>
      return *p1 - *p2;
    }
    p1++;
 5e8:	0505                	addi	a0,a0,1
    p2++;
 5ea:	0585                	addi	a1,a1,1
  while (n-- > 0) {
 5ec:	fed518e3          	bne	a0,a3,5dc <memcmp+0x14>
  }
  return 0;
 5f0:	4501                	li	a0,0
 5f2:	a019                	j	5f8 <memcmp+0x30>
      return *p1 - *p2;
 5f4:	40e7853b          	subw	a0,a5,a4
}
 5f8:	6422                	ld	s0,8(sp)
 5fa:	0141                	addi	sp,sp,16
 5fc:	8082                	ret
  return 0;
 5fe:	4501                	li	a0,0
 600:	bfe5                	j	5f8 <memcmp+0x30>

0000000000000602 <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
 602:	1141                	addi	sp,sp,-16
 604:	e406                	sd	ra,8(sp)
 606:	e022                	sd	s0,0(sp)
 608:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
 60a:	00000097          	auipc	ra,0x0
 60e:	f62080e7          	jalr	-158(ra) # 56c <memmove>
}
 612:	60a2                	ld	ra,8(sp)
 614:	6402                	ld	s0,0(sp)
 616:	0141                	addi	sp,sp,16
 618:	8082                	ret

000000000000061a <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
 61a:	4885                	li	a7,1
 ecall
 61c:	00000073          	ecall
 ret
 620:	8082                	ret

0000000000000622 <exit>:
.global exit
exit:
 li a7, SYS_exit
 622:	4889                	li	a7,2
 ecall
 624:	00000073          	ecall
 ret
 628:	8082                	ret

000000000000062a <wait>:
.global wait
wait:
 li a7, SYS_wait
 62a:	488d                	li	a7,3
 ecall
 62c:	00000073          	ecall
 ret
 630:	8082                	ret

0000000000000632 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
 632:	4891                	li	a7,4
 ecall
 634:	00000073          	ecall
 ret
 638:	8082                	ret

000000000000063a <read>:
.global read
read:
 li a7, SYS_read
 63a:	4895                	li	a7,5
 ecall
 63c:	00000073          	ecall
 ret
 640:	8082                	ret

0000000000000642 <write>:
.global write
write:
 li a7, SYS_write
 642:	48c1                	li	a7,16
 ecall
 644:	00000073          	ecall
 ret
 648:	8082                	ret

000000000000064a <close>:
.global close
close:
 li a7, SYS_close
 64a:	48d5                	li	a7,21
 ecall
 64c:	00000073          	ecall
 ret
 650:	8082                	ret

0000000000000652 <kill>:
.global kill
kill:
 li a7, SYS_kill
 652:	4899                	li	a7,6
 ecall
 654:	00000073          	ecall
 ret
 658:	8082                	ret

000000000000065a <exec>:
.global exec
exec:
 li a7, SYS_exec
 65a:	489d                	li	a7,7
 ecall
 65c:	00000073          	ecall
 ret
 660:	8082                	ret

0000000000000662 <open>:
.global open
open:
 li a7, SYS_open
 662:	48bd                	li	a7,15
 ecall
 664:	00000073          	ecall
 ret
 668:	8082                	ret

000000000000066a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
 66a:	48c5                	li	a7,17
 ecall
 66c:	00000073          	ecall
 ret
 670:	8082                	ret

0000000000000672 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
 672:	48c9                	li	a7,18
 ecall
 674:	00000073          	ecall
 ret
 678:	8082                	ret

000000000000067a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
 67a:	48a1                	li	a7,8
 ecall
 67c:	00000073          	ecall
 ret
 680:	8082                	ret

0000000000000682 <link>:
.global link
link:
 li a7, SYS_link
 682:	48cd                	li	a7,19
 ecall
 684:	00000073          	ecall
 ret
 688:	8082                	ret

000000000000068a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
 68a:	48d1                	li	a7,20
 ecall
 68c:	00000073          	ecall
 ret
 690:	8082                	ret

0000000000000692 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
 692:	48a5                	li	a7,9
 ecall
 694:	00000073          	ecall
 ret
 698:	8082                	ret

000000000000069a <dup>:
.global dup
dup:
 li a7, SYS_dup
 69a:	48a9                	li	a7,10
 ecall
 69c:	00000073          	ecall
 ret
 6a0:	8082                	ret

00000000000006a2 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
 6a2:	48ad                	li	a7,11
 ecall
 6a4:	00000073          	ecall
 ret
 6a8:	8082                	ret

00000000000006aa <sbrk>:
.global sbrk
sbrk:
 li a7, SYS_sbrk
 6aa:	48b1                	li	a7,12
 ecall
 6ac:	00000073          	ecall
 ret
 6b0:	8082                	ret

00000000000006b2 <sleep>:
.global sleep
sleep:
 li a7, SYS_sleep
 6b2:	48b5                	li	a7,13
 ecall
 6b4:	00000073          	ecall
 ret
 6b8:	8082                	ret

00000000000006ba <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
 6ba:	48b9                	li	a7,14
 ecall
 6bc:	00000073          	ecall
 ret
 6c0:	8082                	ret

00000000000006c2 <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
 6c2:	1101                	addi	sp,sp,-32
 6c4:	ec06                	sd	ra,24(sp)
 6c6:	e822                	sd	s0,16(sp)
 6c8:	1000                	addi	s0,sp,32
 6ca:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
 6ce:	4605                	li	a2,1
 6d0:	fef40593          	addi	a1,s0,-17
 6d4:	00000097          	auipc	ra,0x0
 6d8:	f6e080e7          	jalr	-146(ra) # 642 <write>
}
 6dc:	60e2                	ld	ra,24(sp)
 6de:	6442                	ld	s0,16(sp)
 6e0:	6105                	addi	sp,sp,32
 6e2:	8082                	ret

00000000000006e4 <printint>:

static void
printint(int fd, int xx, int base, int sgn)
{
 6e4:	7139                	addi	sp,sp,-64
 6e6:	fc06                	sd	ra,56(sp)
 6e8:	f822                	sd	s0,48(sp)
 6ea:	f426                	sd	s1,40(sp)
 6ec:	f04a                	sd	s2,32(sp)
 6ee:	ec4e                	sd	s3,24(sp)
 6f0:	0080                	addi	s0,sp,64
 6f2:	84aa                	mv	s1,a0
  char buf[16];
  int i, neg;
  uint x;

  neg = 0;
  if(sgn && xx < 0){
 6f4:	c299                	beqz	a3,6fa <printint+0x16>
 6f6:	0805c863          	bltz	a1,786 <printint+0xa2>
    neg = 1;
    x = -xx;
  } else {
    x = xx;
 6fa:	2581                	sext.w	a1,a1
  neg = 0;
 6fc:	4881                	li	a7,0
 6fe:	fc040693          	addi	a3,s0,-64
  }

  i = 0;
 702:	4701                	li	a4,0
  do{
    buf[i++] = digits[x % base];
 704:	2601                	sext.w	a2,a2
 706:	00000517          	auipc	a0,0x0
 70a:	4ba50513          	addi	a0,a0,1210 # bc0 <digits>
 70e:	883a                	mv	a6,a4
 710:	2705                	addiw	a4,a4,1
 712:	02c5f7bb          	remuw	a5,a1,a2
 716:	1782                	slli	a5,a5,0x20
 718:	9381                	srli	a5,a5,0x20
 71a:	97aa                	add	a5,a5,a0
 71c:	0007c783          	lbu	a5,0(a5)
 720:	00f68023          	sb	a5,0(a3)
  }while((x /= base) != 0);
 724:	0005879b          	sext.w	a5,a1
 728:	02c5d5bb          	divuw	a1,a1,a2
 72c:	0685                	addi	a3,a3,1
 72e:	fec7f0e3          	bgeu	a5,a2,70e <printint+0x2a>
  if(neg)
 732:	00088b63          	beqz	a7,748 <printint+0x64>
    buf[i++] = '-';
 736:	fd040793          	addi	a5,s0,-48
 73a:	973e                	add	a4,a4,a5
 73c:	02d00793          	li	a5,45
 740:	fef70823          	sb	a5,-16(a4)
 744:	0028071b          	addiw	a4,a6,2

  while(--i >= 0)
 748:	02e05863          	blez	a4,778 <printint+0x94>
 74c:	fc040793          	addi	a5,s0,-64
 750:	00e78933          	add	s2,a5,a4
 754:	fff78993          	addi	s3,a5,-1
 758:	99ba                	add	s3,s3,a4
 75a:	377d                	addiw	a4,a4,-1
 75c:	1702                	slli	a4,a4,0x20
 75e:	9301                	srli	a4,a4,0x20
 760:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
 764:	fff94583          	lbu	a1,-1(s2)
 768:	8526                	mv	a0,s1
 76a:	00000097          	auipc	ra,0x0
 76e:	f58080e7          	jalr	-168(ra) # 6c2 <putc>
  while(--i >= 0)
 772:	197d                	addi	s2,s2,-1
 774:	ff3918e3          	bne	s2,s3,764 <printint+0x80>
}
 778:	70e2                	ld	ra,56(sp)
 77a:	7442                	ld	s0,48(sp)
 77c:	74a2                	ld	s1,40(sp)
 77e:	7902                	ld	s2,32(sp)
 780:	69e2                	ld	s3,24(sp)
 782:	6121                	addi	sp,sp,64
 784:	8082                	ret
    x = -xx;
 786:	40b005bb          	negw	a1,a1
    neg = 1;
 78a:	4885                	li	a7,1
    x = -xx;
 78c:	bf8d                	j	6fe <printint+0x1a>

000000000000078e <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
 78e:	7119                	addi	sp,sp,-128
 790:	fc86                	sd	ra,120(sp)
 792:	f8a2                	sd	s0,112(sp)
 794:	f4a6                	sd	s1,104(sp)
 796:	f0ca                	sd	s2,96(sp)
 798:	ecce                	sd	s3,88(sp)
 79a:	e8d2                	sd	s4,80(sp)
 79c:	e4d6                	sd	s5,72(sp)
 79e:	e0da                	sd	s6,64(sp)
 7a0:	fc5e                	sd	s7,56(sp)
 7a2:	f862                	sd	s8,48(sp)
 7a4:	f466                	sd	s9,40(sp)
 7a6:	f06a                	sd	s10,32(sp)
 7a8:	ec6e                	sd	s11,24(sp)
 7aa:	0100                	addi	s0,sp,128
  char *s;
  int c, i, state;

  state = 0;
  for(i = 0; fmt[i]; i++){
 7ac:	0005c903          	lbu	s2,0(a1)
 7b0:	18090f63          	beqz	s2,94e <vprintf+0x1c0>
 7b4:	8aaa                	mv	s5,a0
 7b6:	8b32                	mv	s6,a2
 7b8:	00158493          	addi	s1,a1,1
  state = 0;
 7bc:	4981                	li	s3,0
      if(c == '%'){
        state = '%';
      } else {
        putc(fd, c);
      }
    } else if(state == '%'){
 7be:	02500a13          	li	s4,37
      if(c == 'd'){
 7c2:	06400c13          	li	s8,100
        printint(fd, va_arg(ap, int), 10, 1);
      } else if(c == 'l') {
 7c6:	06c00c93          	li	s9,108
        printint(fd, va_arg(ap, uint64), 10, 0);
      } else if(c == 'x') {
 7ca:	07800d13          	li	s10,120
        printint(fd, va_arg(ap, int), 16, 0);
      } else if(c == 'p') {
 7ce:	07000d93          	li	s11,112
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 7d2:	00000b97          	auipc	s7,0x0
 7d6:	3eeb8b93          	addi	s7,s7,1006 # bc0 <digits>
 7da:	a839                	j	7f8 <vprintf+0x6a>
        putc(fd, c);
 7dc:	85ca                	mv	a1,s2
 7de:	8556                	mv	a0,s5
 7e0:	00000097          	auipc	ra,0x0
 7e4:	ee2080e7          	jalr	-286(ra) # 6c2 <putc>
 7e8:	a019                	j	7ee <vprintf+0x60>
    } else if(state == '%'){
 7ea:	01498f63          	beq	s3,s4,808 <vprintf+0x7a>
  for(i = 0; fmt[i]; i++){
 7ee:	0485                	addi	s1,s1,1
 7f0:	fff4c903          	lbu	s2,-1(s1)
 7f4:	14090d63          	beqz	s2,94e <vprintf+0x1c0>
    c = fmt[i] & 0xff;
 7f8:	0009079b          	sext.w	a5,s2
    if(state == 0){
 7fc:	fe0997e3          	bnez	s3,7ea <vprintf+0x5c>
      if(c == '%'){
 800:	fd479ee3          	bne	a5,s4,7dc <vprintf+0x4e>
        state = '%';
 804:	89be                	mv	s3,a5
 806:	b7e5                	j	7ee <vprintf+0x60>
      if(c == 'd'){
 808:	05878063          	beq	a5,s8,848 <vprintf+0xba>
      } else if(c == 'l') {
 80c:	05978c63          	beq	a5,s9,864 <vprintf+0xd6>
      } else if(c == 'x') {
 810:	07a78863          	beq	a5,s10,880 <vprintf+0xf2>
      } else if(c == 'p') {
 814:	09b78463          	beq	a5,s11,89c <vprintf+0x10e>
        printptr(fd, va_arg(ap, uint64));
      } else if(c == 's'){
 818:	07300713          	li	a4,115
 81c:	0ce78663          	beq	a5,a4,8e8 <vprintf+0x15a>
          s = "(null)";
        while(*s != 0){
          putc(fd, *s);
          s++;
        }
      } else if(c == 'c'){
 820:	06300713          	li	a4,99
 824:	0ee78e63          	beq	a5,a4,920 <vprintf+0x192>
        putc(fd, va_arg(ap, uint));
      } else if(c == '%'){
 828:	11478863          	beq	a5,s4,938 <vprintf+0x1aa>
        putc(fd, c);
      } else {
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
 82c:	85d2                	mv	a1,s4
 82e:	8556                	mv	a0,s5
 830:	00000097          	auipc	ra,0x0
 834:	e92080e7          	jalr	-366(ra) # 6c2 <putc>
        putc(fd, c);
 838:	85ca                	mv	a1,s2
 83a:	8556                	mv	a0,s5
 83c:	00000097          	auipc	ra,0x0
 840:	e86080e7          	jalr	-378(ra) # 6c2 <putc>
      }
      state = 0;
 844:	4981                	li	s3,0
 846:	b765                	j	7ee <vprintf+0x60>
        printint(fd, va_arg(ap, int), 10, 1);
 848:	008b0913          	addi	s2,s6,8
 84c:	4685                	li	a3,1
 84e:	4629                	li	a2,10
 850:	000b2583          	lw	a1,0(s6)
 854:	8556                	mv	a0,s5
 856:	00000097          	auipc	ra,0x0
 85a:	e8e080e7          	jalr	-370(ra) # 6e4 <printint>
 85e:	8b4a                	mv	s6,s2
      state = 0;
 860:	4981                	li	s3,0
 862:	b771                	j	7ee <vprintf+0x60>
        printint(fd, va_arg(ap, uint64), 10, 0);
 864:	008b0913          	addi	s2,s6,8
 868:	4681                	li	a3,0
 86a:	4629                	li	a2,10
 86c:	000b2583          	lw	a1,0(s6)
 870:	8556                	mv	a0,s5
 872:	00000097          	auipc	ra,0x0
 876:	e72080e7          	jalr	-398(ra) # 6e4 <printint>
 87a:	8b4a                	mv	s6,s2
      state = 0;
 87c:	4981                	li	s3,0
 87e:	bf85                	j	7ee <vprintf+0x60>
        printint(fd, va_arg(ap, int), 16, 0);
 880:	008b0913          	addi	s2,s6,8
 884:	4681                	li	a3,0
 886:	4641                	li	a2,16
 888:	000b2583          	lw	a1,0(s6)
 88c:	8556                	mv	a0,s5
 88e:	00000097          	auipc	ra,0x0
 892:	e56080e7          	jalr	-426(ra) # 6e4 <printint>
 896:	8b4a                	mv	s6,s2
      state = 0;
 898:	4981                	li	s3,0
 89a:	bf91                	j	7ee <vprintf+0x60>
        printptr(fd, va_arg(ap, uint64));
 89c:	008b0793          	addi	a5,s6,8
 8a0:	f8f43423          	sd	a5,-120(s0)
 8a4:	000b3983          	ld	s3,0(s6)
  putc(fd, '0');
 8a8:	03000593          	li	a1,48
 8ac:	8556                	mv	a0,s5
 8ae:	00000097          	auipc	ra,0x0
 8b2:	e14080e7          	jalr	-492(ra) # 6c2 <putc>
  putc(fd, 'x');
 8b6:	85ea                	mv	a1,s10
 8b8:	8556                	mv	a0,s5
 8ba:	00000097          	auipc	ra,0x0
 8be:	e08080e7          	jalr	-504(ra) # 6c2 <putc>
 8c2:	4941                	li	s2,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
 8c4:	03c9d793          	srli	a5,s3,0x3c
 8c8:	97de                	add	a5,a5,s7
 8ca:	0007c583          	lbu	a1,0(a5)
 8ce:	8556                	mv	a0,s5
 8d0:	00000097          	auipc	ra,0x0
 8d4:	df2080e7          	jalr	-526(ra) # 6c2 <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
 8d8:	0992                	slli	s3,s3,0x4
 8da:	397d                	addiw	s2,s2,-1
 8dc:	fe0914e3          	bnez	s2,8c4 <vprintf+0x136>
        printptr(fd, va_arg(ap, uint64));
 8e0:	f8843b03          	ld	s6,-120(s0)
      state = 0;
 8e4:	4981                	li	s3,0
 8e6:	b721                	j	7ee <vprintf+0x60>
        s = va_arg(ap, char*);
 8e8:	008b0993          	addi	s3,s6,8
 8ec:	000b3903          	ld	s2,0(s6)
        if(s == 0)
 8f0:	02090163          	beqz	s2,912 <vprintf+0x184>
        while(*s != 0){
 8f4:	00094583          	lbu	a1,0(s2)
 8f8:	c9a1                	beqz	a1,948 <vprintf+0x1ba>
          putc(fd, *s);
 8fa:	8556                	mv	a0,s5
 8fc:	00000097          	auipc	ra,0x0
 900:	dc6080e7          	jalr	-570(ra) # 6c2 <putc>
          s++;
 904:	0905                	addi	s2,s2,1
        while(*s != 0){
 906:	00094583          	lbu	a1,0(s2)
 90a:	f9e5                	bnez	a1,8fa <vprintf+0x16c>
        s = va_arg(ap, char*);
 90c:	8b4e                	mv	s6,s3
      state = 0;
 90e:	4981                	li	s3,0
 910:	bdf9                	j	7ee <vprintf+0x60>
          s = "(null)";
 912:	00000917          	auipc	s2,0x0
 916:	2a690913          	addi	s2,s2,678 # bb8 <longjmp_1+0xa>
        while(*s != 0){
 91a:	02800593          	li	a1,40
 91e:	bff1                	j	8fa <vprintf+0x16c>
        putc(fd, va_arg(ap, uint));
 920:	008b0913          	addi	s2,s6,8
 924:	000b4583          	lbu	a1,0(s6)
 928:	8556                	mv	a0,s5
 92a:	00000097          	auipc	ra,0x0
 92e:	d98080e7          	jalr	-616(ra) # 6c2 <putc>
 932:	8b4a                	mv	s6,s2
      state = 0;
 934:	4981                	li	s3,0
 936:	bd65                	j	7ee <vprintf+0x60>
        putc(fd, c);
 938:	85d2                	mv	a1,s4
 93a:	8556                	mv	a0,s5
 93c:	00000097          	auipc	ra,0x0
 940:	d86080e7          	jalr	-634(ra) # 6c2 <putc>
      state = 0;
 944:	4981                	li	s3,0
 946:	b565                	j	7ee <vprintf+0x60>
        s = va_arg(ap, char*);
 948:	8b4e                	mv	s6,s3
      state = 0;
 94a:	4981                	li	s3,0
 94c:	b54d                	j	7ee <vprintf+0x60>
    }
  }
}
 94e:	70e6                	ld	ra,120(sp)
 950:	7446                	ld	s0,112(sp)
 952:	74a6                	ld	s1,104(sp)
 954:	7906                	ld	s2,96(sp)
 956:	69e6                	ld	s3,88(sp)
 958:	6a46                	ld	s4,80(sp)
 95a:	6aa6                	ld	s5,72(sp)
 95c:	6b06                	ld	s6,64(sp)
 95e:	7be2                	ld	s7,56(sp)
 960:	7c42                	ld	s8,48(sp)
 962:	7ca2                	ld	s9,40(sp)
 964:	7d02                	ld	s10,32(sp)
 966:	6de2                	ld	s11,24(sp)
 968:	6109                	addi	sp,sp,128
 96a:	8082                	ret

000000000000096c <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
 96c:	715d                	addi	sp,sp,-80
 96e:	ec06                	sd	ra,24(sp)
 970:	e822                	sd	s0,16(sp)
 972:	1000                	addi	s0,sp,32
 974:	e010                	sd	a2,0(s0)
 976:	e414                	sd	a3,8(s0)
 978:	e818                	sd	a4,16(s0)
 97a:	ec1c                	sd	a5,24(s0)
 97c:	03043023          	sd	a6,32(s0)
 980:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
 984:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
 988:	8622                	mv	a2,s0
 98a:	00000097          	auipc	ra,0x0
 98e:	e04080e7          	jalr	-508(ra) # 78e <vprintf>
}
 992:	60e2                	ld	ra,24(sp)
 994:	6442                	ld	s0,16(sp)
 996:	6161                	addi	sp,sp,80
 998:	8082                	ret

000000000000099a <printf>:

void
printf(const char *fmt, ...)
{
 99a:	711d                	addi	sp,sp,-96
 99c:	ec06                	sd	ra,24(sp)
 99e:	e822                	sd	s0,16(sp)
 9a0:	1000                	addi	s0,sp,32
 9a2:	e40c                	sd	a1,8(s0)
 9a4:	e810                	sd	a2,16(s0)
 9a6:	ec14                	sd	a3,24(s0)
 9a8:	f018                	sd	a4,32(s0)
 9aa:	f41c                	sd	a5,40(s0)
 9ac:	03043823          	sd	a6,48(s0)
 9b0:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
 9b4:	00840613          	addi	a2,s0,8
 9b8:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
 9bc:	85aa                	mv	a1,a0
 9be:	4505                	li	a0,1
 9c0:	00000097          	auipc	ra,0x0
 9c4:	dce080e7          	jalr	-562(ra) # 78e <vprintf>
}
 9c8:	60e2                	ld	ra,24(sp)
 9ca:	6442                	ld	s0,16(sp)
 9cc:	6125                	addi	sp,sp,96
 9ce:	8082                	ret

00000000000009d0 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
 9d0:	1141                	addi	sp,sp,-16
 9d2:	e422                	sd	s0,8(sp)
 9d4:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header*)ap - 1;
 9d6:	ff050693          	addi	a3,a0,-16
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 9da:	00000797          	auipc	a5,0x0
 9de:	2067b783          	ld	a5,518(a5) # be0 <freep>
 9e2:	a805                	j	a12 <free+0x42>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
      break;
  if(bp + bp->s.size == p->s.ptr){
    bp->s.size += p->s.ptr->s.size;
 9e4:	4618                	lw	a4,8(a2)
 9e6:	9db9                	addw	a1,a1,a4
 9e8:	feb52c23          	sw	a1,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
 9ec:	6398                	ld	a4,0(a5)
 9ee:	6318                	ld	a4,0(a4)
 9f0:	fee53823          	sd	a4,-16(a0)
 9f4:	a091                	j	a38 <free+0x68>
  } else
    bp->s.ptr = p->s.ptr;
  if(p + p->s.size == bp){
    p->s.size += bp->s.size;
 9f6:	ff852703          	lw	a4,-8(a0)
 9fa:	9e39                	addw	a2,a2,a4
 9fc:	c790                	sw	a2,8(a5)
    p->s.ptr = bp->s.ptr;
 9fe:	ff053703          	ld	a4,-16(a0)
 a02:	e398                	sd	a4,0(a5)
 a04:	a099                	j	a4a <free+0x7a>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a06:	6398                	ld	a4,0(a5)
 a08:	00e7e463          	bltu	a5,a4,a10 <free+0x40>
 a0c:	00e6ea63          	bltu	a3,a4,a20 <free+0x50>
{
 a10:	87ba                	mv	a5,a4
  for(p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
 a12:	fed7fae3          	bgeu	a5,a3,a06 <free+0x36>
 a16:	6398                	ld	a4,0(a5)
 a18:	00e6e463          	bltu	a3,a4,a20 <free+0x50>
    if(p >= p->s.ptr && (bp > p || bp < p->s.ptr))
 a1c:	fee7eae3          	bltu	a5,a4,a10 <free+0x40>
  if(bp + bp->s.size == p->s.ptr){
 a20:	ff852583          	lw	a1,-8(a0)
 a24:	6390                	ld	a2,0(a5)
 a26:	02059713          	slli	a4,a1,0x20
 a2a:	9301                	srli	a4,a4,0x20
 a2c:	0712                	slli	a4,a4,0x4
 a2e:	9736                	add	a4,a4,a3
 a30:	fae60ae3          	beq	a2,a4,9e4 <free+0x14>
    bp->s.ptr = p->s.ptr;
 a34:	fec53823          	sd	a2,-16(a0)
  if(p + p->s.size == bp){
 a38:	4790                	lw	a2,8(a5)
 a3a:	02061713          	slli	a4,a2,0x20
 a3e:	9301                	srli	a4,a4,0x20
 a40:	0712                	slli	a4,a4,0x4
 a42:	973e                	add	a4,a4,a5
 a44:	fae689e3          	beq	a3,a4,9f6 <free+0x26>
  } else
    p->s.ptr = bp;
 a48:	e394                	sd	a3,0(a5)
  freep = p;
 a4a:	00000717          	auipc	a4,0x0
 a4e:	18f73b23          	sd	a5,406(a4) # be0 <freep>
}
 a52:	6422                	ld	s0,8(sp)
 a54:	0141                	addi	sp,sp,16
 a56:	8082                	ret

0000000000000a58 <malloc>:
  return freep;
}

void*
malloc(uint nbytes)
{
 a58:	7139                	addi	sp,sp,-64
 a5a:	fc06                	sd	ra,56(sp)
 a5c:	f822                	sd	s0,48(sp)
 a5e:	f426                	sd	s1,40(sp)
 a60:	f04a                	sd	s2,32(sp)
 a62:	ec4e                	sd	s3,24(sp)
 a64:	e852                	sd	s4,16(sp)
 a66:	e456                	sd	s5,8(sp)
 a68:	e05a                	sd	s6,0(sp)
 a6a:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1)/sizeof(Header) + 1;
 a6c:	02051493          	slli	s1,a0,0x20
 a70:	9081                	srli	s1,s1,0x20
 a72:	04bd                	addi	s1,s1,15
 a74:	8091                	srli	s1,s1,0x4
 a76:	0014899b          	addiw	s3,s1,1
 a7a:	0485                	addi	s1,s1,1
  if((prevp = freep) == 0){
 a7c:	00000517          	auipc	a0,0x0
 a80:	16453503          	ld	a0,356(a0) # be0 <freep>
 a84:	c515                	beqz	a0,ab0 <malloc+0x58>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 a86:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 a88:	4798                	lw	a4,8(a5)
 a8a:	02977f63          	bgeu	a4,s1,ac8 <malloc+0x70>
 a8e:	8a4e                	mv	s4,s3
 a90:	0009871b          	sext.w	a4,s3
 a94:	6685                	lui	a3,0x1
 a96:	00d77363          	bgeu	a4,a3,a9c <malloc+0x44>
 a9a:	6a05                	lui	s4,0x1
 a9c:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
 aa0:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void*)(p + 1);
    }
    if(p == freep)
 aa4:	00000917          	auipc	s2,0x0
 aa8:	13c90913          	addi	s2,s2,316 # be0 <freep>
  if(p == (char*)-1)
 aac:	5afd                	li	s5,-1
 aae:	a88d                	j	b20 <malloc+0xc8>
    base.s.ptr = freep = prevp = &base;
 ab0:	00000797          	auipc	a5,0x0
 ab4:	21878793          	addi	a5,a5,536 # cc8 <base>
 ab8:	00000717          	auipc	a4,0x0
 abc:	12f73423          	sd	a5,296(a4) # be0 <freep>
 ac0:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
 ac2:	0007a423          	sw	zero,8(a5)
    if(p->s.size >= nunits){
 ac6:	b7e1                	j	a8e <malloc+0x36>
      if(p->s.size == nunits)
 ac8:	02e48b63          	beq	s1,a4,afe <malloc+0xa6>
        p->s.size -= nunits;
 acc:	4137073b          	subw	a4,a4,s3
 ad0:	c798                	sw	a4,8(a5)
        p += p->s.size;
 ad2:	1702                	slli	a4,a4,0x20
 ad4:	9301                	srli	a4,a4,0x20
 ad6:	0712                	slli	a4,a4,0x4
 ad8:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
 ada:	0137a423          	sw	s3,8(a5)
      freep = prevp;
 ade:	00000717          	auipc	a4,0x0
 ae2:	10a73123          	sd	a0,258(a4) # be0 <freep>
      return (void*)(p + 1);
 ae6:	01078513          	addi	a0,a5,16
      if((p = morecore(nunits)) == 0)
        return 0;
  }
}
 aea:	70e2                	ld	ra,56(sp)
 aec:	7442                	ld	s0,48(sp)
 aee:	74a2                	ld	s1,40(sp)
 af0:	7902                	ld	s2,32(sp)
 af2:	69e2                	ld	s3,24(sp)
 af4:	6a42                	ld	s4,16(sp)
 af6:	6aa2                	ld	s5,8(sp)
 af8:	6b02                	ld	s6,0(sp)
 afa:	6121                	addi	sp,sp,64
 afc:	8082                	ret
        prevp->s.ptr = p->s.ptr;
 afe:	6398                	ld	a4,0(a5)
 b00:	e118                	sd	a4,0(a0)
 b02:	bff1                	j	ade <malloc+0x86>
  hp->s.size = nu;
 b04:	01652423          	sw	s6,8(a0)
  free((void*)(hp + 1));
 b08:	0541                	addi	a0,a0,16
 b0a:	00000097          	auipc	ra,0x0
 b0e:	ec6080e7          	jalr	-314(ra) # 9d0 <free>
  return freep;
 b12:	00093503          	ld	a0,0(s2)
      if((p = morecore(nunits)) == 0)
 b16:	d971                	beqz	a0,aea <malloc+0x92>
  for(p = prevp->s.ptr; ; prevp = p, p = p->s.ptr){
 b18:	611c                	ld	a5,0(a0)
    if(p->s.size >= nunits){
 b1a:	4798                	lw	a4,8(a5)
 b1c:	fa9776e3          	bgeu	a4,s1,ac8 <malloc+0x70>
    if(p == freep)
 b20:	00093703          	ld	a4,0(s2)
 b24:	853e                	mv	a0,a5
 b26:	fef719e3          	bne	a4,a5,b18 <malloc+0xc0>
  p = sbrk(nu * sizeof(Header));
 b2a:	8552                	mv	a0,s4
 b2c:	00000097          	auipc	ra,0x0
 b30:	b7e080e7          	jalr	-1154(ra) # 6aa <sbrk>
  if(p == (char*)-1)
 b34:	fd5518e3          	bne	a0,s5,b04 <malloc+0xac>
        return 0;
 b38:	4501                	li	a0,0
 b3a:	bf45                	j	aea <malloc+0x92>

0000000000000b3c <setjmp>:
 b3c:	e100                	sd	s0,0(a0)
 b3e:	e504                	sd	s1,8(a0)
 b40:	01253823          	sd	s2,16(a0)
 b44:	01353c23          	sd	s3,24(a0)
 b48:	03453023          	sd	s4,32(a0)
 b4c:	03553423          	sd	s5,40(a0)
 b50:	03653823          	sd	s6,48(a0)
 b54:	03753c23          	sd	s7,56(a0)
 b58:	05853023          	sd	s8,64(a0)
 b5c:	05953423          	sd	s9,72(a0)
 b60:	05a53823          	sd	s10,80(a0)
 b64:	05b53c23          	sd	s11,88(a0)
 b68:	06153023          	sd	ra,96(a0)
 b6c:	06253423          	sd	sp,104(a0)
 b70:	4501                	li	a0,0
 b72:	8082                	ret

0000000000000b74 <longjmp>:
 b74:	6100                	ld	s0,0(a0)
 b76:	6504                	ld	s1,8(a0)
 b78:	01053903          	ld	s2,16(a0)
 b7c:	01853983          	ld	s3,24(a0)
 b80:	02053a03          	ld	s4,32(a0)
 b84:	02853a83          	ld	s5,40(a0)
 b88:	03053b03          	ld	s6,48(a0)
 b8c:	03853b83          	ld	s7,56(a0)
 b90:	04053c03          	ld	s8,64(a0)
 b94:	04853c83          	ld	s9,72(a0)
 b98:	05053d03          	ld	s10,80(a0)
 b9c:	05853d83          	ld	s11,88(a0)
 ba0:	06053083          	ld	ra,96(a0)
 ba4:	06853103          	ld	sp,104(a0)
 ba8:	c199                	beqz	a1,bae <longjmp_1>
 baa:	852e                	mv	a0,a1
 bac:	8082                	ret

0000000000000bae <longjmp_1>:
 bae:	4505                	li	a0,1
 bb0:	8082                	ret
