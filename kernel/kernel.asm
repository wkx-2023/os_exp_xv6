
kernel/kernel：     文件格式 elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	0000a117          	auipc	sp,0xa
    80000004:	2c813103          	ld	sp,712(sp) # 8000a2c8 <_GLOBAL_OFFSET_TABLE_+0x8>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	3b8050ef          	jal	800053ce <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    8000001c:	1101                	addi	sp,sp,-32
    8000001e:	ec06                	sd	ra,24(sp)
    80000020:	e822                	sd	s0,16(sp)
    80000022:	e426                	sd	s1,8(sp)
    80000024:	e04a                	sd	s2,0(sp)
    80000026:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000028:	03451793          	slli	a5,a0,0x34
    8000002c:	e7a9                	bnez	a5,80000076 <kfree+0x5a>
    8000002e:	84aa                	mv	s1,a0
    80000030:	0002d797          	auipc	a5,0x2d
    80000034:	5e878793          	addi	a5,a5,1512 # 8002d618 <end>
    80000038:	02f56f63          	bltu	a0,a5,80000076 <kfree+0x5a>
    8000003c:	47c5                	li	a5,17
    8000003e:	07ee                	slli	a5,a5,0x1b
    80000040:	02f57b63          	bgeu	a0,a5,80000076 <kfree+0x5a>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000044:	6605                	lui	a2,0x1
    80000046:	4585                	li	a1,1
    80000048:	106000ef          	jal	8000014e <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    8000004c:	0000a917          	auipc	s2,0xa
    80000050:	2c490913          	addi	s2,s2,708 # 8000a310 <kmem>
    80000054:	854a                	mv	a0,s2
    80000056:	5b5050ef          	jal	80005e0a <acquire>
  r->next = kmem.freelist;
    8000005a:	01893783          	ld	a5,24(s2)
    8000005e:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000060:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000064:	854a                	mv	a0,s2
    80000066:	63d050ef          	jal	80005ea2 <release>
}
    8000006a:	60e2                	ld	ra,24(sp)
    8000006c:	6442                	ld	s0,16(sp)
    8000006e:	64a2                	ld	s1,8(sp)
    80000070:	6902                	ld	s2,0(sp)
    80000072:	6105                	addi	sp,sp,32
    80000074:	8082                	ret
    panic("kfree");
    80000076:	00007517          	auipc	a0,0x7
    8000007a:	f8a50513          	addi	a0,a0,-118 # 80007000 <etext>
    8000007e:	2d1050ef          	jal	80005b4e <panic>

0000000080000082 <freerange>:
{
    80000082:	7179                	addi	sp,sp,-48
    80000084:	f406                	sd	ra,40(sp)
    80000086:	f022                	sd	s0,32(sp)
    80000088:	ec26                	sd	s1,24(sp)
    8000008a:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    8000008c:	6785                	lui	a5,0x1
    8000008e:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000092:	00e504b3          	add	s1,a0,a4
    80000096:	777d                	lui	a4,0xfffff
    80000098:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    8000009a:	94be                	add	s1,s1,a5
    8000009c:	0295e263          	bltu	a1,s1,800000c0 <freerange+0x3e>
    800000a0:	e84a                	sd	s2,16(sp)
    800000a2:	e44e                	sd	s3,8(sp)
    800000a4:	e052                	sd	s4,0(sp)
    800000a6:	892e                	mv	s2,a1
    kfree(p);
    800000a8:	7a7d                	lui	s4,0xfffff
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    800000aa:	6985                	lui	s3,0x1
    kfree(p);
    800000ac:	01448533          	add	a0,s1,s4
    800000b0:	f6dff0ef          	jal	8000001c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    800000b4:	94ce                	add	s1,s1,s3
    800000b6:	fe997be3          	bgeu	s2,s1,800000ac <freerange+0x2a>
    800000ba:	6942                	ld	s2,16(sp)
    800000bc:	69a2                	ld	s3,8(sp)
    800000be:	6a02                	ld	s4,0(sp)
}
    800000c0:	70a2                	ld	ra,40(sp)
    800000c2:	7402                	ld	s0,32(sp)
    800000c4:	64e2                	ld	s1,24(sp)
    800000c6:	6145                	addi	sp,sp,48
    800000c8:	8082                	ret

00000000800000ca <kinit>:
{
    800000ca:	1141                	addi	sp,sp,-16
    800000cc:	e406                	sd	ra,8(sp)
    800000ce:	e022                	sd	s0,0(sp)
    800000d0:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    800000d2:	00007597          	auipc	a1,0x7
    800000d6:	f3e58593          	addi	a1,a1,-194 # 80007010 <etext+0x10>
    800000da:	0000a517          	auipc	a0,0xa
    800000de:	23650513          	addi	a0,a0,566 # 8000a310 <kmem>
    800000e2:	4a9050ef          	jal	80005d8a <initlock>
  freerange(end, (void*)PHYSTOP);
    800000e6:	45c5                	li	a1,17
    800000e8:	05ee                	slli	a1,a1,0x1b
    800000ea:	0002d517          	auipc	a0,0x2d
    800000ee:	52e50513          	addi	a0,a0,1326 # 8002d618 <end>
    800000f2:	f91ff0ef          	jal	80000082 <freerange>
}
    800000f6:	60a2                	ld	ra,8(sp)
    800000f8:	6402                	ld	s0,0(sp)
    800000fa:	0141                	addi	sp,sp,16
    800000fc:	8082                	ret

00000000800000fe <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    800000fe:	1101                	addi	sp,sp,-32
    80000100:	ec06                	sd	ra,24(sp)
    80000102:	e822                	sd	s0,16(sp)
    80000104:	e426                	sd	s1,8(sp)
    80000106:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000108:	0000a497          	auipc	s1,0xa
    8000010c:	20848493          	addi	s1,s1,520 # 8000a310 <kmem>
    80000110:	8526                	mv	a0,s1
    80000112:	4f9050ef          	jal	80005e0a <acquire>
  r = kmem.freelist;
    80000116:	6c84                	ld	s1,24(s1)
  if(r)
    80000118:	c485                	beqz	s1,80000140 <kalloc+0x42>
    kmem.freelist = r->next;
    8000011a:	609c                	ld	a5,0(s1)
    8000011c:	0000a517          	auipc	a0,0xa
    80000120:	1f450513          	addi	a0,a0,500 # 8000a310 <kmem>
    80000124:	ed1c                	sd	a5,24(a0)
  release(&kmem.lock);
    80000126:	57d050ef          	jal	80005ea2 <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    8000012a:	6605                	lui	a2,0x1
    8000012c:	4595                	li	a1,5
    8000012e:	8526                	mv	a0,s1
    80000130:	01e000ef          	jal	8000014e <memset>
  return (void*)r;
}
    80000134:	8526                	mv	a0,s1
    80000136:	60e2                	ld	ra,24(sp)
    80000138:	6442                	ld	s0,16(sp)
    8000013a:	64a2                	ld	s1,8(sp)
    8000013c:	6105                	addi	sp,sp,32
    8000013e:	8082                	ret
  release(&kmem.lock);
    80000140:	0000a517          	auipc	a0,0xa
    80000144:	1d050513          	addi	a0,a0,464 # 8000a310 <kmem>
    80000148:	55b050ef          	jal	80005ea2 <release>
  if(r)
    8000014c:	b7e5                	j	80000134 <kalloc+0x36>

000000008000014e <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    8000014e:	1141                	addi	sp,sp,-16
    80000150:	e422                	sd	s0,8(sp)
    80000152:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000154:	ca19                	beqz	a2,8000016a <memset+0x1c>
    80000156:	87aa                	mv	a5,a0
    80000158:	1602                	slli	a2,a2,0x20
    8000015a:	9201                	srli	a2,a2,0x20
    8000015c:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000160:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000164:	0785                	addi	a5,a5,1
    80000166:	fee79de3          	bne	a5,a4,80000160 <memset+0x12>
  }
  return dst;
}
    8000016a:	6422                	ld	s0,8(sp)
    8000016c:	0141                	addi	sp,sp,16
    8000016e:	8082                	ret

0000000080000170 <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000170:	1141                	addi	sp,sp,-16
    80000172:	e422                	sd	s0,8(sp)
    80000174:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000176:	ca05                	beqz	a2,800001a6 <memcmp+0x36>
    80000178:	fff6069b          	addiw	a3,a2,-1 # fff <_entry-0x7ffff001>
    8000017c:	1682                	slli	a3,a3,0x20
    8000017e:	9281                	srli	a3,a3,0x20
    80000180:	0685                	addi	a3,a3,1
    80000182:	96aa                	add	a3,a3,a0
    if(*s1 != *s2)
    80000184:	00054783          	lbu	a5,0(a0)
    80000188:	0005c703          	lbu	a4,0(a1)
    8000018c:	00e79863          	bne	a5,a4,8000019c <memcmp+0x2c>
      return *s1 - *s2;
    s1++, s2++;
    80000190:	0505                	addi	a0,a0,1
    80000192:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000194:	fed518e3          	bne	a0,a3,80000184 <memcmp+0x14>
  }

  return 0;
    80000198:	4501                	li	a0,0
    8000019a:	a019                	j	800001a0 <memcmp+0x30>
      return *s1 - *s2;
    8000019c:	40e7853b          	subw	a0,a5,a4
}
    800001a0:	6422                	ld	s0,8(sp)
    800001a2:	0141                	addi	sp,sp,16
    800001a4:	8082                	ret
  return 0;
    800001a6:	4501                	li	a0,0
    800001a8:	bfe5                	j	800001a0 <memcmp+0x30>

00000000800001aa <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    800001aa:	1141                	addi	sp,sp,-16
    800001ac:	e422                	sd	s0,8(sp)
    800001ae:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    800001b0:	c205                	beqz	a2,800001d0 <memmove+0x26>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    800001b2:	02a5e263          	bltu	a1,a0,800001d6 <memmove+0x2c>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    800001b6:	1602                	slli	a2,a2,0x20
    800001b8:	9201                	srli	a2,a2,0x20
    800001ba:	00c587b3          	add	a5,a1,a2
{
    800001be:	872a                	mv	a4,a0
      *d++ = *s++;
    800001c0:	0585                	addi	a1,a1,1
    800001c2:	0705                	addi	a4,a4,1 # fffffffffffff001 <end+0xffffffff7ffd19e9>
    800001c4:	fff5c683          	lbu	a3,-1(a1)
    800001c8:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    800001cc:	feb79ae3          	bne	a5,a1,800001c0 <memmove+0x16>

  return dst;
}
    800001d0:	6422                	ld	s0,8(sp)
    800001d2:	0141                	addi	sp,sp,16
    800001d4:	8082                	ret
  if(s < d && s + n > d){
    800001d6:	02061693          	slli	a3,a2,0x20
    800001da:	9281                	srli	a3,a3,0x20
    800001dc:	00d58733          	add	a4,a1,a3
    800001e0:	fce57be3          	bgeu	a0,a4,800001b6 <memmove+0xc>
    d += n;
    800001e4:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    800001e6:	fff6079b          	addiw	a5,a2,-1
    800001ea:	1782                	slli	a5,a5,0x20
    800001ec:	9381                	srli	a5,a5,0x20
    800001ee:	fff7c793          	not	a5,a5
    800001f2:	97ba                	add	a5,a5,a4
      *--d = *--s;
    800001f4:	177d                	addi	a4,a4,-1
    800001f6:	16fd                	addi	a3,a3,-1
    800001f8:	00074603          	lbu	a2,0(a4)
    800001fc:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000200:	fef71ae3          	bne	a4,a5,800001f4 <memmove+0x4a>
    80000204:	b7f1                	j	800001d0 <memmove+0x26>

0000000080000206 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000206:	1141                	addi	sp,sp,-16
    80000208:	e406                	sd	ra,8(sp)
    8000020a:	e022                	sd	s0,0(sp)
    8000020c:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    8000020e:	f9dff0ef          	jal	800001aa <memmove>
}
    80000212:	60a2                	ld	ra,8(sp)
    80000214:	6402                	ld	s0,0(sp)
    80000216:	0141                	addi	sp,sp,16
    80000218:	8082                	ret

000000008000021a <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    8000021a:	1141                	addi	sp,sp,-16
    8000021c:	e422                	sd	s0,8(sp)
    8000021e:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000220:	ce11                	beqz	a2,8000023c <strncmp+0x22>
    80000222:	00054783          	lbu	a5,0(a0)
    80000226:	cf89                	beqz	a5,80000240 <strncmp+0x26>
    80000228:	0005c703          	lbu	a4,0(a1)
    8000022c:	00f71a63          	bne	a4,a5,80000240 <strncmp+0x26>
    n--, p++, q++;
    80000230:	367d                	addiw	a2,a2,-1
    80000232:	0505                	addi	a0,a0,1
    80000234:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000236:	f675                	bnez	a2,80000222 <strncmp+0x8>
  if(n == 0)
    return 0;
    80000238:	4501                	li	a0,0
    8000023a:	a801                	j	8000024a <strncmp+0x30>
    8000023c:	4501                	li	a0,0
    8000023e:	a031                	j	8000024a <strncmp+0x30>
  return (uchar)*p - (uchar)*q;
    80000240:	00054503          	lbu	a0,0(a0)
    80000244:	0005c783          	lbu	a5,0(a1)
    80000248:	9d1d                	subw	a0,a0,a5
}
    8000024a:	6422                	ld	s0,8(sp)
    8000024c:	0141                	addi	sp,sp,16
    8000024e:	8082                	ret

0000000080000250 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000250:	1141                	addi	sp,sp,-16
    80000252:	e422                	sd	s0,8(sp)
    80000254:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000256:	87aa                	mv	a5,a0
    80000258:	86b2                	mv	a3,a2
    8000025a:	367d                	addiw	a2,a2,-1
    8000025c:	02d05563          	blez	a3,80000286 <strncpy+0x36>
    80000260:	0785                	addi	a5,a5,1
    80000262:	0005c703          	lbu	a4,0(a1)
    80000266:	fee78fa3          	sb	a4,-1(a5)
    8000026a:	0585                	addi	a1,a1,1
    8000026c:	f775                	bnez	a4,80000258 <strncpy+0x8>
    ;
  while(n-- > 0)
    8000026e:	873e                	mv	a4,a5
    80000270:	9fb5                	addw	a5,a5,a3
    80000272:	37fd                	addiw	a5,a5,-1
    80000274:	00c05963          	blez	a2,80000286 <strncpy+0x36>
    *s++ = 0;
    80000278:	0705                	addi	a4,a4,1
    8000027a:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    8000027e:	40e786bb          	subw	a3,a5,a4
    80000282:	fed04be3          	bgtz	a3,80000278 <strncpy+0x28>
  return os;
}
    80000286:	6422                	ld	s0,8(sp)
    80000288:	0141                	addi	sp,sp,16
    8000028a:	8082                	ret

000000008000028c <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    8000028c:	1141                	addi	sp,sp,-16
    8000028e:	e422                	sd	s0,8(sp)
    80000290:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000292:	02c05363          	blez	a2,800002b8 <safestrcpy+0x2c>
    80000296:	fff6069b          	addiw	a3,a2,-1
    8000029a:	1682                	slli	a3,a3,0x20
    8000029c:	9281                	srli	a3,a3,0x20
    8000029e:	96ae                	add	a3,a3,a1
    800002a0:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    800002a2:	00d58963          	beq	a1,a3,800002b4 <safestrcpy+0x28>
    800002a6:	0585                	addi	a1,a1,1
    800002a8:	0785                	addi	a5,a5,1
    800002aa:	fff5c703          	lbu	a4,-1(a1)
    800002ae:	fee78fa3          	sb	a4,-1(a5)
    800002b2:	fb65                	bnez	a4,800002a2 <safestrcpy+0x16>
    ;
  *s = 0;
    800002b4:	00078023          	sb	zero,0(a5)
  return os;
}
    800002b8:	6422                	ld	s0,8(sp)
    800002ba:	0141                	addi	sp,sp,16
    800002bc:	8082                	ret

00000000800002be <strlen>:

int
strlen(const char *s)
{
    800002be:	1141                	addi	sp,sp,-16
    800002c0:	e422                	sd	s0,8(sp)
    800002c2:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    800002c4:	00054783          	lbu	a5,0(a0)
    800002c8:	cf91                	beqz	a5,800002e4 <strlen+0x26>
    800002ca:	0505                	addi	a0,a0,1
    800002cc:	87aa                	mv	a5,a0
    800002ce:	86be                	mv	a3,a5
    800002d0:	0785                	addi	a5,a5,1
    800002d2:	fff7c703          	lbu	a4,-1(a5)
    800002d6:	ff65                	bnez	a4,800002ce <strlen+0x10>
    800002d8:	40a6853b          	subw	a0,a3,a0
    800002dc:	2505                	addiw	a0,a0,1
    ;
  return n;
}
    800002de:	6422                	ld	s0,8(sp)
    800002e0:	0141                	addi	sp,sp,16
    800002e2:	8082                	ret
  for(n = 0; s[n]; n++)
    800002e4:	4501                	li	a0,0
    800002e6:	bfe5                	j	800002de <strlen+0x20>

00000000800002e8 <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    800002e8:	1141                	addi	sp,sp,-16
    800002ea:	e406                	sd	ra,8(sp)
    800002ec:	e022                	sd	s0,0(sp)
    800002ee:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    800002f0:	371000ef          	jal	80000e60 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    800002f4:	0000a717          	auipc	a4,0xa
    800002f8:	fec70713          	addi	a4,a4,-20 # 8000a2e0 <started>
  if(cpuid() == 0){
    800002fc:	c51d                	beqz	a0,8000032a <main+0x42>
    while(started == 0)
    800002fe:	431c                	lw	a5,0(a4)
    80000300:	2781                	sext.w	a5,a5
    80000302:	dff5                	beqz	a5,800002fe <main+0x16>
      ;
    __sync_synchronize();
    80000304:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000308:	359000ef          	jal	80000e60 <cpuid>
    8000030c:	85aa                	mv	a1,a0
    8000030e:	00007517          	auipc	a0,0x7
    80000312:	d2a50513          	addi	a0,a0,-726 # 80007038 <etext+0x38>
    80000316:	552050ef          	jal	80005868 <printf>
    kvminithart();    // turn on paging
    8000031a:	080000ef          	jal	8000039a <kvminithart>
    trapinithart();   // install kernel trap vector
    8000031e:	710010ef          	jal	80001a2e <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000322:	2c7040ef          	jal	80004de8 <plicinithart>
  }

  scheduler();        
    80000326:	042010ef          	jal	80001368 <scheduler>
    consoleinit();
    8000032a:	468050ef          	jal	80005792 <consoleinit>
    printfinit();
    8000032e:	05d050ef          	jal	80005b8a <printfinit>
    printf("\n");
    80000332:	00007517          	auipc	a0,0x7
    80000336:	ce650513          	addi	a0,a0,-794 # 80007018 <etext+0x18>
    8000033a:	52e050ef          	jal	80005868 <printf>
    printf("xv6 kernel is booting\n");
    8000033e:	00007517          	auipc	a0,0x7
    80000342:	ce250513          	addi	a0,a0,-798 # 80007020 <etext+0x20>
    80000346:	522050ef          	jal	80005868 <printf>
    printf("\n");
    8000034a:	00007517          	auipc	a0,0x7
    8000034e:	cce50513          	addi	a0,a0,-818 # 80007018 <etext+0x18>
    80000352:	516050ef          	jal	80005868 <printf>
    kinit();         // physical page allocator
    80000356:	d75ff0ef          	jal	800000ca <kinit>
    kvminit();       // create kernel page table
    8000035a:	2ca000ef          	jal	80000624 <kvminit>
    kvminithart();   // turn on paging
    8000035e:	03c000ef          	jal	8000039a <kvminithart>
    procinit();      // process table
    80000362:	24d000ef          	jal	80000dae <procinit>
    trapinit();      // trap vectors
    80000366:	6a4010ef          	jal	80001a0a <trapinit>
    trapinithart();  // install kernel trap vector
    8000036a:	6c4010ef          	jal	80001a2e <trapinithart>
    plicinit();      // set up interrupt controller
    8000036e:	261040ef          	jal	80004dce <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000372:	277040ef          	jal	80004de8 <plicinithart>
    binit();         // buffer cache
    80000376:	53f010ef          	jal	800020b4 <binit>
    iinit();         // inode table
    8000037a:	2c4020ef          	jal	8000263e <iinit>
    fileinit();      // file table
    8000037e:	1b6030ef          	jal	80003534 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000382:	357040ef          	jal	80004ed8 <virtio_disk_init>
    userinit();      // first user process
    80000386:	5f9000ef          	jal	8000117e <userinit>
    __sync_synchronize();
    8000038a:	0330000f          	fence	rw,rw
    started = 1;
    8000038e:	4785                	li	a5,1
    80000390:	0000a717          	auipc	a4,0xa
    80000394:	f4f72823          	sw	a5,-176(a4) # 8000a2e0 <started>
    80000398:	b779                	j	80000326 <main+0x3e>

000000008000039a <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    8000039a:	1141                	addi	sp,sp,-16
    8000039c:	e422                	sd	s0,8(sp)
    8000039e:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    800003a0:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    800003a4:	0000a797          	auipc	a5,0xa
    800003a8:	f447b783          	ld	a5,-188(a5) # 8000a2e8 <kernel_pagetable>
    800003ac:	83b1                	srli	a5,a5,0xc
    800003ae:	577d                	li	a4,-1
    800003b0:	177e                	slli	a4,a4,0x3f
    800003b2:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    800003b4:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    800003b8:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    800003bc:	6422                	ld	s0,8(sp)
    800003be:	0141                	addi	sp,sp,16
    800003c0:	8082                	ret

00000000800003c2 <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    800003c2:	7139                	addi	sp,sp,-64
    800003c4:	fc06                	sd	ra,56(sp)
    800003c6:	f822                	sd	s0,48(sp)
    800003c8:	f426                	sd	s1,40(sp)
    800003ca:	f04a                	sd	s2,32(sp)
    800003cc:	ec4e                	sd	s3,24(sp)
    800003ce:	e852                	sd	s4,16(sp)
    800003d0:	e456                	sd	s5,8(sp)
    800003d2:	e05a                	sd	s6,0(sp)
    800003d4:	0080                	addi	s0,sp,64
    800003d6:	84aa                	mv	s1,a0
    800003d8:	89ae                	mv	s3,a1
    800003da:	8ab2                	mv	s5,a2
  if(va >= MAXVA)
    800003dc:	57fd                	li	a5,-1
    800003de:	83e9                	srli	a5,a5,0x1a
    800003e0:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    800003e2:	4b31                	li	s6,12
  if(va >= MAXVA)
    800003e4:	02b7fc63          	bgeu	a5,a1,8000041c <walk+0x5a>
    panic("walk");
    800003e8:	00007517          	auipc	a0,0x7
    800003ec:	c6850513          	addi	a0,a0,-920 # 80007050 <etext+0x50>
    800003f0:	75e050ef          	jal	80005b4e <panic>
    pte_t *pte = &pagetable[PX(level, va)];
    if(*pte & PTE_V) {
      pagetable = (pagetable_t)PTE2PA(*pte);
    } else {
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    800003f4:	060a8263          	beqz	s5,80000458 <walk+0x96>
    800003f8:	d07ff0ef          	jal	800000fe <kalloc>
    800003fc:	84aa                	mv	s1,a0
    800003fe:	c139                	beqz	a0,80000444 <walk+0x82>
        return 0;
      memset(pagetable, 0, PGSIZE);
    80000400:	6605                	lui	a2,0x1
    80000402:	4581                	li	a1,0
    80000404:	d4bff0ef          	jal	8000014e <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80000408:	00c4d793          	srli	a5,s1,0xc
    8000040c:	07aa                	slli	a5,a5,0xa
    8000040e:	0017e793          	ori	a5,a5,1
    80000412:	00f93023          	sd	a5,0(s2)
  for(int level = 2; level > 0; level--) {
    80000416:	3a5d                	addiw	s4,s4,-9 # ffffffffffffeff7 <end+0xffffffff7ffd19df>
    80000418:	036a0063          	beq	s4,s6,80000438 <walk+0x76>
    pte_t *pte = &pagetable[PX(level, va)];
    8000041c:	0149d933          	srl	s2,s3,s4
    80000420:	1ff97913          	andi	s2,s2,511
    80000424:	090e                	slli	s2,s2,0x3
    80000426:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000428:	00093483          	ld	s1,0(s2)
    8000042c:	0014f793          	andi	a5,s1,1
    80000430:	d3f1                	beqz	a5,800003f4 <walk+0x32>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000432:	80a9                	srli	s1,s1,0xa
    80000434:	04b2                	slli	s1,s1,0xc
    80000436:	b7c5                	j	80000416 <walk+0x54>
    }
  }
  return &pagetable[PX(0, va)];
    80000438:	00c9d513          	srli	a0,s3,0xc
    8000043c:	1ff57513          	andi	a0,a0,511
    80000440:	050e                	slli	a0,a0,0x3
    80000442:	9526                	add	a0,a0,s1
}
    80000444:	70e2                	ld	ra,56(sp)
    80000446:	7442                	ld	s0,48(sp)
    80000448:	74a2                	ld	s1,40(sp)
    8000044a:	7902                	ld	s2,32(sp)
    8000044c:	69e2                	ld	s3,24(sp)
    8000044e:	6a42                	ld	s4,16(sp)
    80000450:	6aa2                	ld	s5,8(sp)
    80000452:	6b02                	ld	s6,0(sp)
    80000454:	6121                	addi	sp,sp,64
    80000456:	8082                	ret
        return 0;
    80000458:	4501                	li	a0,0
    8000045a:	b7ed                	j	80000444 <walk+0x82>

000000008000045c <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    8000045c:	57fd                	li	a5,-1
    8000045e:	83e9                	srli	a5,a5,0x1a
    80000460:	00b7f463          	bgeu	a5,a1,80000468 <walkaddr+0xc>
    return 0;
    80000464:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80000466:	8082                	ret
{
    80000468:	1141                	addi	sp,sp,-16
    8000046a:	e406                	sd	ra,8(sp)
    8000046c:	e022                	sd	s0,0(sp)
    8000046e:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    80000470:	4601                	li	a2,0
    80000472:	f51ff0ef          	jal	800003c2 <walk>
  if(pte == 0)
    80000476:	c105                	beqz	a0,80000496 <walkaddr+0x3a>
  if((*pte & PTE_V) == 0)
    80000478:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    8000047a:	0117f693          	andi	a3,a5,17
    8000047e:	4745                	li	a4,17
    return 0;
    80000480:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    80000482:	00e68663          	beq	a3,a4,8000048e <walkaddr+0x32>
}
    80000486:	60a2                	ld	ra,8(sp)
    80000488:	6402                	ld	s0,0(sp)
    8000048a:	0141                	addi	sp,sp,16
    8000048c:	8082                	ret
  pa = PTE2PA(*pte);
    8000048e:	83a9                	srli	a5,a5,0xa
    80000490:	00c79513          	slli	a0,a5,0xc
  return pa;
    80000494:	bfcd                	j	80000486 <walkaddr+0x2a>
    return 0;
    80000496:	4501                	li	a0,0
    80000498:	b7fd                	j	80000486 <walkaddr+0x2a>

000000008000049a <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    8000049a:	715d                	addi	sp,sp,-80
    8000049c:	e486                	sd	ra,72(sp)
    8000049e:	e0a2                	sd	s0,64(sp)
    800004a0:	fc26                	sd	s1,56(sp)
    800004a2:	f84a                	sd	s2,48(sp)
    800004a4:	f44e                	sd	s3,40(sp)
    800004a6:	f052                	sd	s4,32(sp)
    800004a8:	ec56                	sd	s5,24(sp)
    800004aa:	e85a                	sd	s6,16(sp)
    800004ac:	e45e                	sd	s7,8(sp)
    800004ae:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    800004b0:	03459793          	slli	a5,a1,0x34
    800004b4:	e7a9                	bnez	a5,800004fe <mappages+0x64>
    800004b6:	8aaa                	mv	s5,a0
    800004b8:	8b3a                	mv	s6,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    800004ba:	03461793          	slli	a5,a2,0x34
    800004be:	e7b1                	bnez	a5,8000050a <mappages+0x70>
    panic("mappages: size not aligned");

  if(size == 0)
    800004c0:	ca39                	beqz	a2,80000516 <mappages+0x7c>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    800004c2:	77fd                	lui	a5,0xfffff
    800004c4:	963e                	add	a2,a2,a5
    800004c6:	00b609b3          	add	s3,a2,a1
  a = va;
    800004ca:	892e                	mv	s2,a1
    800004cc:	40b68a33          	sub	s4,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    800004d0:	6b85                	lui	s7,0x1
    800004d2:	014904b3          	add	s1,s2,s4
    if((pte = walk(pagetable, a, 1)) == 0)
    800004d6:	4605                	li	a2,1
    800004d8:	85ca                	mv	a1,s2
    800004da:	8556                	mv	a0,s5
    800004dc:	ee7ff0ef          	jal	800003c2 <walk>
    800004e0:	c539                	beqz	a0,8000052e <mappages+0x94>
    if(*pte & PTE_V)
    800004e2:	611c                	ld	a5,0(a0)
    800004e4:	8b85                	andi	a5,a5,1
    800004e6:	ef95                	bnez	a5,80000522 <mappages+0x88>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800004e8:	80b1                	srli	s1,s1,0xc
    800004ea:	04aa                	slli	s1,s1,0xa
    800004ec:	0164e4b3          	or	s1,s1,s6
    800004f0:	0014e493          	ori	s1,s1,1
    800004f4:	e104                	sd	s1,0(a0)
    if(a == last)
    800004f6:	05390863          	beq	s2,s3,80000546 <mappages+0xac>
    a += PGSIZE;
    800004fa:	995e                	add	s2,s2,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800004fc:	bfd9                	j	800004d2 <mappages+0x38>
    panic("mappages: va not aligned");
    800004fe:	00007517          	auipc	a0,0x7
    80000502:	b5a50513          	addi	a0,a0,-1190 # 80007058 <etext+0x58>
    80000506:	648050ef          	jal	80005b4e <panic>
    panic("mappages: size not aligned");
    8000050a:	00007517          	auipc	a0,0x7
    8000050e:	b6e50513          	addi	a0,a0,-1170 # 80007078 <etext+0x78>
    80000512:	63c050ef          	jal	80005b4e <panic>
    panic("mappages: size");
    80000516:	00007517          	auipc	a0,0x7
    8000051a:	b8250513          	addi	a0,a0,-1150 # 80007098 <etext+0x98>
    8000051e:	630050ef          	jal	80005b4e <panic>
      panic("mappages: remap");
    80000522:	00007517          	auipc	a0,0x7
    80000526:	b8650513          	addi	a0,a0,-1146 # 800070a8 <etext+0xa8>
    8000052a:	624050ef          	jal	80005b4e <panic>
      return -1;
    8000052e:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    80000530:	60a6                	ld	ra,72(sp)
    80000532:	6406                	ld	s0,64(sp)
    80000534:	74e2                	ld	s1,56(sp)
    80000536:	7942                	ld	s2,48(sp)
    80000538:	79a2                	ld	s3,40(sp)
    8000053a:	7a02                	ld	s4,32(sp)
    8000053c:	6ae2                	ld	s5,24(sp)
    8000053e:	6b42                	ld	s6,16(sp)
    80000540:	6ba2                	ld	s7,8(sp)
    80000542:	6161                	addi	sp,sp,80
    80000544:	8082                	ret
  return 0;
    80000546:	4501                	li	a0,0
    80000548:	b7e5                	j	80000530 <mappages+0x96>

000000008000054a <kvmmap>:
{
    8000054a:	1141                	addi	sp,sp,-16
    8000054c:	e406                	sd	ra,8(sp)
    8000054e:	e022                	sd	s0,0(sp)
    80000550:	0800                	addi	s0,sp,16
    80000552:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    80000554:	86b2                	mv	a3,a2
    80000556:	863e                	mv	a2,a5
    80000558:	f43ff0ef          	jal	8000049a <mappages>
    8000055c:	e509                	bnez	a0,80000566 <kvmmap+0x1c>
}
    8000055e:	60a2                	ld	ra,8(sp)
    80000560:	6402                	ld	s0,0(sp)
    80000562:	0141                	addi	sp,sp,16
    80000564:	8082                	ret
    panic("kvmmap");
    80000566:	00007517          	auipc	a0,0x7
    8000056a:	b5250513          	addi	a0,a0,-1198 # 800070b8 <etext+0xb8>
    8000056e:	5e0050ef          	jal	80005b4e <panic>

0000000080000572 <kvmmake>:
{
    80000572:	1101                	addi	sp,sp,-32
    80000574:	ec06                	sd	ra,24(sp)
    80000576:	e822                	sd	s0,16(sp)
    80000578:	e426                	sd	s1,8(sp)
    8000057a:	e04a                	sd	s2,0(sp)
    8000057c:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    8000057e:	b81ff0ef          	jal	800000fe <kalloc>
    80000582:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    80000584:	6605                	lui	a2,0x1
    80000586:	4581                	li	a1,0
    80000588:	bc7ff0ef          	jal	8000014e <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    8000058c:	4719                	li	a4,6
    8000058e:	6685                	lui	a3,0x1
    80000590:	10000637          	lui	a2,0x10000
    80000594:	100005b7          	lui	a1,0x10000
    80000598:	8526                	mv	a0,s1
    8000059a:	fb1ff0ef          	jal	8000054a <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    8000059e:	4719                	li	a4,6
    800005a0:	6685                	lui	a3,0x1
    800005a2:	10001637          	lui	a2,0x10001
    800005a6:	100015b7          	lui	a1,0x10001
    800005aa:	8526                	mv	a0,s1
    800005ac:	f9fff0ef          	jal	8000054a <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    800005b0:	4719                	li	a4,6
    800005b2:	040006b7          	lui	a3,0x4000
    800005b6:	0c000637          	lui	a2,0xc000
    800005ba:	0c0005b7          	lui	a1,0xc000
    800005be:	8526                	mv	a0,s1
    800005c0:	f8bff0ef          	jal	8000054a <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    800005c4:	00007917          	auipc	s2,0x7
    800005c8:	a3c90913          	addi	s2,s2,-1476 # 80007000 <etext>
    800005cc:	4729                	li	a4,10
    800005ce:	80007697          	auipc	a3,0x80007
    800005d2:	a3268693          	addi	a3,a3,-1486 # 7000 <_entry-0x7fff9000>
    800005d6:	4605                	li	a2,1
    800005d8:	067e                	slli	a2,a2,0x1f
    800005da:	85b2                	mv	a1,a2
    800005dc:	8526                	mv	a0,s1
    800005de:	f6dff0ef          	jal	8000054a <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    800005e2:	46c5                	li	a3,17
    800005e4:	06ee                	slli	a3,a3,0x1b
    800005e6:	4719                	li	a4,6
    800005e8:	412686b3          	sub	a3,a3,s2
    800005ec:	864a                	mv	a2,s2
    800005ee:	85ca                	mv	a1,s2
    800005f0:	8526                	mv	a0,s1
    800005f2:	f59ff0ef          	jal	8000054a <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800005f6:	4729                	li	a4,10
    800005f8:	6685                	lui	a3,0x1
    800005fa:	00006617          	auipc	a2,0x6
    800005fe:	a0660613          	addi	a2,a2,-1530 # 80006000 <_trampoline>
    80000602:	040005b7          	lui	a1,0x4000
    80000606:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000608:	05b2                	slli	a1,a1,0xc
    8000060a:	8526                	mv	a0,s1
    8000060c:	f3fff0ef          	jal	8000054a <kvmmap>
  proc_mapstacks(kpgtbl);
    80000610:	8526                	mv	a0,s1
    80000612:	708000ef          	jal	80000d1a <proc_mapstacks>
}
    80000616:	8526                	mv	a0,s1
    80000618:	60e2                	ld	ra,24(sp)
    8000061a:	6442                	ld	s0,16(sp)
    8000061c:	64a2                	ld	s1,8(sp)
    8000061e:	6902                	ld	s2,0(sp)
    80000620:	6105                	addi	sp,sp,32
    80000622:	8082                	ret

0000000080000624 <kvminit>:
{
    80000624:	1141                	addi	sp,sp,-16
    80000626:	e406                	sd	ra,8(sp)
    80000628:	e022                	sd	s0,0(sp)
    8000062a:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    8000062c:	f47ff0ef          	jal	80000572 <kvmmake>
    80000630:	0000a797          	auipc	a5,0xa
    80000634:	caa7bc23          	sd	a0,-840(a5) # 8000a2e8 <kernel_pagetable>
}
    80000638:	60a2                	ld	ra,8(sp)
    8000063a:	6402                	ld	s0,0(sp)
    8000063c:	0141                	addi	sp,sp,16
    8000063e:	8082                	ret

0000000080000640 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80000640:	1101                	addi	sp,sp,-32
    80000642:	ec06                	sd	ra,24(sp)
    80000644:	e822                	sd	s0,16(sp)
    80000646:	e426                	sd	s1,8(sp)
    80000648:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    8000064a:	ab5ff0ef          	jal	800000fe <kalloc>
    8000064e:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80000650:	c509                	beqz	a0,8000065a <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    80000652:	6605                	lui	a2,0x1
    80000654:	4581                	li	a1,0
    80000656:	af9ff0ef          	jal	8000014e <memset>
  return pagetable;
}
    8000065a:	8526                	mv	a0,s1
    8000065c:	60e2                	ld	ra,24(sp)
    8000065e:	6442                	ld	s0,16(sp)
    80000660:	64a2                	ld	s1,8(sp)
    80000662:	6105                	addi	sp,sp,32
    80000664:	8082                	ret

0000000080000666 <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    80000666:	7139                	addi	sp,sp,-64
    80000668:	fc06                	sd	ra,56(sp)
    8000066a:	f822                	sd	s0,48(sp)
    8000066c:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    8000066e:	03459793          	slli	a5,a1,0x34
    80000672:	e38d                	bnez	a5,80000694 <uvmunmap+0x2e>
    80000674:	f04a                	sd	s2,32(sp)
    80000676:	ec4e                	sd	s3,24(sp)
    80000678:	e852                	sd	s4,16(sp)
    8000067a:	e456                	sd	s5,8(sp)
    8000067c:	e05a                	sd	s6,0(sp)
    8000067e:	8a2a                	mv	s4,a0
    80000680:	892e                	mv	s2,a1
    80000682:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80000684:	0632                	slli	a2,a2,0xc
    80000686:	00b609b3          	add	s3,a2,a1
    8000068a:	6b05                	lui	s6,0x1
    8000068c:	0535f963          	bgeu	a1,s3,800006de <uvmunmap+0x78>
    80000690:	f426                	sd	s1,40(sp)
    80000692:	a015                	j	800006b6 <uvmunmap+0x50>
    80000694:	f426                	sd	s1,40(sp)
    80000696:	f04a                	sd	s2,32(sp)
    80000698:	ec4e                	sd	s3,24(sp)
    8000069a:	e852                	sd	s4,16(sp)
    8000069c:	e456                	sd	s5,8(sp)
    8000069e:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    800006a0:	00007517          	auipc	a0,0x7
    800006a4:	a2050513          	addi	a0,a0,-1504 # 800070c0 <etext+0xc0>
    800006a8:	4a6050ef          	jal	80005b4e <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    800006ac:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    800006b0:	995a                	add	s2,s2,s6
    800006b2:	03397563          	bgeu	s2,s3,800006dc <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    800006b6:	4601                	li	a2,0
    800006b8:	85ca                	mv	a1,s2
    800006ba:	8552                	mv	a0,s4
    800006bc:	d07ff0ef          	jal	800003c2 <walk>
    800006c0:	84aa                	mv	s1,a0
    800006c2:	d57d                	beqz	a0,800006b0 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    800006c4:	611c                	ld	a5,0(a0)
    800006c6:	0017f713          	andi	a4,a5,1
    800006ca:	d37d                	beqz	a4,800006b0 <uvmunmap+0x4a>
    if(do_free){
    800006cc:	fe0a80e3          	beqz	s5,800006ac <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    800006d0:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    800006d2:	00c79513          	slli	a0,a5,0xc
    800006d6:	947ff0ef          	jal	8000001c <kfree>
    800006da:	bfc9                	j	800006ac <uvmunmap+0x46>
    800006dc:	74a2                	ld	s1,40(sp)
    800006de:	7902                	ld	s2,32(sp)
    800006e0:	69e2                	ld	s3,24(sp)
    800006e2:	6a42                	ld	s4,16(sp)
    800006e4:	6aa2                	ld	s5,8(sp)
    800006e6:	6b02                	ld	s6,0(sp)
  }
}
    800006e8:	70e2                	ld	ra,56(sp)
    800006ea:	7442                	ld	s0,48(sp)
    800006ec:	6121                	addi	sp,sp,64
    800006ee:	8082                	ret

00000000800006f0 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800006f0:	1101                	addi	sp,sp,-32
    800006f2:	ec06                	sd	ra,24(sp)
    800006f4:	e822                	sd	s0,16(sp)
    800006f6:	e426                	sd	s1,8(sp)
    800006f8:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800006fa:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800006fc:	00b67d63          	bgeu	a2,a1,80000716 <uvmdealloc+0x26>
    80000700:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    80000702:	6785                	lui	a5,0x1
    80000704:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80000706:	00f60733          	add	a4,a2,a5
    8000070a:	76fd                	lui	a3,0xfffff
    8000070c:	8f75                	and	a4,a4,a3
    8000070e:	97ae                	add	a5,a5,a1
    80000710:	8ff5                	and	a5,a5,a3
    80000712:	00f76863          	bltu	a4,a5,80000722 <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    80000716:	8526                	mv	a0,s1
    80000718:	60e2                	ld	ra,24(sp)
    8000071a:	6442                	ld	s0,16(sp)
    8000071c:	64a2                	ld	s1,8(sp)
    8000071e:	6105                	addi	sp,sp,32
    80000720:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    80000722:	8f99                	sub	a5,a5,a4
    80000724:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    80000726:	4685                	li	a3,1
    80000728:	0007861b          	sext.w	a2,a5
    8000072c:	85ba                	mv	a1,a4
    8000072e:	f39ff0ef          	jal	80000666 <uvmunmap>
    80000732:	b7d5                	j	80000716 <uvmdealloc+0x26>

0000000080000734 <uvmalloc>:
  if(newsz < oldsz)
    80000734:	08b66f63          	bltu	a2,a1,800007d2 <uvmalloc+0x9e>
{
    80000738:	7139                	addi	sp,sp,-64
    8000073a:	fc06                	sd	ra,56(sp)
    8000073c:	f822                	sd	s0,48(sp)
    8000073e:	ec4e                	sd	s3,24(sp)
    80000740:	e852                	sd	s4,16(sp)
    80000742:	e456                	sd	s5,8(sp)
    80000744:	0080                	addi	s0,sp,64
    80000746:	8aaa                	mv	s5,a0
    80000748:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    8000074a:	6785                	lui	a5,0x1
    8000074c:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000074e:	95be                	add	a1,a1,a5
    80000750:	77fd                	lui	a5,0xfffff
    80000752:	00f5f9b3          	and	s3,a1,a5
  for(a = oldsz; a < newsz; a += PGSIZE){
    80000756:	08c9f063          	bgeu	s3,a2,800007d6 <uvmalloc+0xa2>
    8000075a:	f426                	sd	s1,40(sp)
    8000075c:	f04a                	sd	s2,32(sp)
    8000075e:	e05a                	sd	s6,0(sp)
    80000760:	894e                	mv	s2,s3
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80000762:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80000766:	999ff0ef          	jal	800000fe <kalloc>
    8000076a:	84aa                	mv	s1,a0
    if(mem == 0){
    8000076c:	c515                	beqz	a0,80000798 <uvmalloc+0x64>
    memset(mem, 0, PGSIZE);
    8000076e:	6605                	lui	a2,0x1
    80000770:	4581                	li	a1,0
    80000772:	9ddff0ef          	jal	8000014e <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80000776:	875a                	mv	a4,s6
    80000778:	86a6                	mv	a3,s1
    8000077a:	6605                	lui	a2,0x1
    8000077c:	85ca                	mv	a1,s2
    8000077e:	8556                	mv	a0,s5
    80000780:	d1bff0ef          	jal	8000049a <mappages>
    80000784:	e915                	bnez	a0,800007b8 <uvmalloc+0x84>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80000786:	6785                	lui	a5,0x1
    80000788:	993e                	add	s2,s2,a5
    8000078a:	fd496ee3          	bltu	s2,s4,80000766 <uvmalloc+0x32>
  return newsz;
    8000078e:	8552                	mv	a0,s4
    80000790:	74a2                	ld	s1,40(sp)
    80000792:	7902                	ld	s2,32(sp)
    80000794:	6b02                	ld	s6,0(sp)
    80000796:	a811                	j	800007aa <uvmalloc+0x76>
      uvmdealloc(pagetable, a, oldsz);
    80000798:	864e                	mv	a2,s3
    8000079a:	85ca                	mv	a1,s2
    8000079c:	8556                	mv	a0,s5
    8000079e:	f53ff0ef          	jal	800006f0 <uvmdealloc>
      return 0;
    800007a2:	4501                	li	a0,0
    800007a4:	74a2                	ld	s1,40(sp)
    800007a6:	7902                	ld	s2,32(sp)
    800007a8:	6b02                	ld	s6,0(sp)
}
    800007aa:	70e2                	ld	ra,56(sp)
    800007ac:	7442                	ld	s0,48(sp)
    800007ae:	69e2                	ld	s3,24(sp)
    800007b0:	6a42                	ld	s4,16(sp)
    800007b2:	6aa2                	ld	s5,8(sp)
    800007b4:	6121                	addi	sp,sp,64
    800007b6:	8082                	ret
      kfree(mem);
    800007b8:	8526                	mv	a0,s1
    800007ba:	863ff0ef          	jal	8000001c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    800007be:	864e                	mv	a2,s3
    800007c0:	85ca                	mv	a1,s2
    800007c2:	8556                	mv	a0,s5
    800007c4:	f2dff0ef          	jal	800006f0 <uvmdealloc>
      return 0;
    800007c8:	4501                	li	a0,0
    800007ca:	74a2                	ld	s1,40(sp)
    800007cc:	7902                	ld	s2,32(sp)
    800007ce:	6b02                	ld	s6,0(sp)
    800007d0:	bfe9                	j	800007aa <uvmalloc+0x76>
    return oldsz;
    800007d2:	852e                	mv	a0,a1
}
    800007d4:	8082                	ret
  return newsz;
    800007d6:	8532                	mv	a0,a2
    800007d8:	bfc9                	j	800007aa <uvmalloc+0x76>

00000000800007da <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800007da:	7179                	addi	sp,sp,-48
    800007dc:	f406                	sd	ra,40(sp)
    800007de:	f022                	sd	s0,32(sp)
    800007e0:	ec26                	sd	s1,24(sp)
    800007e2:	e84a                	sd	s2,16(sp)
    800007e4:	e44e                	sd	s3,8(sp)
    800007e6:	e052                	sd	s4,0(sp)
    800007e8:	1800                	addi	s0,sp,48
    800007ea:	8a2a                	mv	s4,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800007ec:	84aa                	mv	s1,a0
    800007ee:	6905                	lui	s2,0x1
    800007f0:	992a                	add	s2,s2,a0
    pte_t pte = pagetable[i];
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800007f2:	4985                	li	s3,1
    800007f4:	a819                	j	8000080a <freewalk+0x30>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
    800007f6:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800007f8:	00c79513          	slli	a0,a5,0xc
    800007fc:	fdfff0ef          	jal	800007da <freewalk>
      pagetable[i] = 0;
    80000800:	0004b023          	sd	zero,0(s1)
  for(int i = 0; i < 512; i++){
    80000804:	04a1                	addi	s1,s1,8
    80000806:	01248f63          	beq	s1,s2,80000824 <freewalk+0x4a>
    pte_t pte = pagetable[i];
    8000080a:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    8000080c:	00f7f713          	andi	a4,a5,15
    80000810:	ff3703e3          	beq	a4,s3,800007f6 <freewalk+0x1c>
    } else if(pte & PTE_V){
    80000814:	8b85                	andi	a5,a5,1
    80000816:	d7fd                	beqz	a5,80000804 <freewalk+0x2a>
      panic("freewalk: leaf");
    80000818:	00007517          	auipc	a0,0x7
    8000081c:	8c050513          	addi	a0,a0,-1856 # 800070d8 <etext+0xd8>
    80000820:	32e050ef          	jal	80005b4e <panic>
    }
  }
  kfree((void*)pagetable);
    80000824:	8552                	mv	a0,s4
    80000826:	ff6ff0ef          	jal	8000001c <kfree>
}
    8000082a:	70a2                	ld	ra,40(sp)
    8000082c:	7402                	ld	s0,32(sp)
    8000082e:	64e2                	ld	s1,24(sp)
    80000830:	6942                	ld	s2,16(sp)
    80000832:	69a2                	ld	s3,8(sp)
    80000834:	6a02                	ld	s4,0(sp)
    80000836:	6145                	addi	sp,sp,48
    80000838:	8082                	ret

000000008000083a <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    8000083a:	1101                	addi	sp,sp,-32
    8000083c:	ec06                	sd	ra,24(sp)
    8000083e:	e822                	sd	s0,16(sp)
    80000840:	e426                	sd	s1,8(sp)
    80000842:	1000                	addi	s0,sp,32
    80000844:	84aa                	mv	s1,a0
  if(sz > 0)
    80000846:	e989                	bnez	a1,80000858 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80000848:	8526                	mv	a0,s1
    8000084a:	f91ff0ef          	jal	800007da <freewalk>
}
    8000084e:	60e2                	ld	ra,24(sp)
    80000850:	6442                	ld	s0,16(sp)
    80000852:	64a2                	ld	s1,8(sp)
    80000854:	6105                	addi	sp,sp,32
    80000856:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80000858:	6785                	lui	a5,0x1
    8000085a:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    8000085c:	95be                	add	a1,a1,a5
    8000085e:	4685                	li	a3,1
    80000860:	00c5d613          	srli	a2,a1,0xc
    80000864:	4581                	li	a1,0
    80000866:	e01ff0ef          	jal	80000666 <uvmunmap>
    8000086a:	bff9                	j	80000848 <uvmfree+0xe>

000000008000086c <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    8000086c:	ce49                	beqz	a2,80000906 <uvmcopy+0x9a>
{
    8000086e:	715d                	addi	sp,sp,-80
    80000870:	e486                	sd	ra,72(sp)
    80000872:	e0a2                	sd	s0,64(sp)
    80000874:	fc26                	sd	s1,56(sp)
    80000876:	f84a                	sd	s2,48(sp)
    80000878:	f44e                	sd	s3,40(sp)
    8000087a:	f052                	sd	s4,32(sp)
    8000087c:	ec56                	sd	s5,24(sp)
    8000087e:	e85a                	sd	s6,16(sp)
    80000880:	e45e                	sd	s7,8(sp)
    80000882:	0880                	addi	s0,sp,80
    80000884:	8aaa                	mv	s5,a0
    80000886:	8b2e                	mv	s6,a1
    80000888:	8a32                	mv	s4,a2
  for(i = 0; i < sz; i += PGSIZE){
    8000088a:	4481                	li	s1,0
    8000088c:	a029                	j	80000896 <uvmcopy+0x2a>
    8000088e:	6785                	lui	a5,0x1
    80000890:	94be                	add	s1,s1,a5
    80000892:	0544fe63          	bgeu	s1,s4,800008ee <uvmcopy+0x82>
    if((pte = walk(old, i, 0)) == 0)
    80000896:	4601                	li	a2,0
    80000898:	85a6                	mv	a1,s1
    8000089a:	8556                	mv	a0,s5
    8000089c:	b27ff0ef          	jal	800003c2 <walk>
    800008a0:	d57d                	beqz	a0,8000088e <uvmcopy+0x22>
      continue;   // page table entry hasn't been allocated
    if((*pte & PTE_V) == 0)
    800008a2:	6118                	ld	a4,0(a0)
    800008a4:	00177793          	andi	a5,a4,1
    800008a8:	d3fd                	beqz	a5,8000088e <uvmcopy+0x22>
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    800008aa:	00a75593          	srli	a1,a4,0xa
    800008ae:	00c59b93          	slli	s7,a1,0xc
    flags = PTE_FLAGS(*pte);
    800008b2:	3ff77913          	andi	s2,a4,1023
    if((mem = kalloc()) == 0)
    800008b6:	849ff0ef          	jal	800000fe <kalloc>
    800008ba:	89aa                	mv	s3,a0
    800008bc:	c105                	beqz	a0,800008dc <uvmcopy+0x70>
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    800008be:	6605                	lui	a2,0x1
    800008c0:	85de                	mv	a1,s7
    800008c2:	8e9ff0ef          	jal	800001aa <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    800008c6:	874a                	mv	a4,s2
    800008c8:	86ce                	mv	a3,s3
    800008ca:	6605                	lui	a2,0x1
    800008cc:	85a6                	mv	a1,s1
    800008ce:	855a                	mv	a0,s6
    800008d0:	bcbff0ef          	jal	8000049a <mappages>
    800008d4:	dd4d                	beqz	a0,8000088e <uvmcopy+0x22>
      kfree(mem);
    800008d6:	854e                	mv	a0,s3
    800008d8:	f44ff0ef          	jal	8000001c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800008dc:	4685                	li	a3,1
    800008de:	00c4d613          	srli	a2,s1,0xc
    800008e2:	4581                	li	a1,0
    800008e4:	855a                	mv	a0,s6
    800008e6:	d81ff0ef          	jal	80000666 <uvmunmap>
  return -1;
    800008ea:	557d                	li	a0,-1
    800008ec:	a011                	j	800008f0 <uvmcopy+0x84>
  return 0;
    800008ee:	4501                	li	a0,0
}
    800008f0:	60a6                	ld	ra,72(sp)
    800008f2:	6406                	ld	s0,64(sp)
    800008f4:	74e2                	ld	s1,56(sp)
    800008f6:	7942                	ld	s2,48(sp)
    800008f8:	79a2                	ld	s3,40(sp)
    800008fa:	7a02                	ld	s4,32(sp)
    800008fc:	6ae2                	ld	s5,24(sp)
    800008fe:	6b42                	ld	s6,16(sp)
    80000900:	6ba2                	ld	s7,8(sp)
    80000902:	6161                	addi	sp,sp,80
    80000904:	8082                	ret
  return 0;
    80000906:	4501                	li	a0,0
}
    80000908:	8082                	ret

000000008000090a <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    8000090a:	1141                	addi	sp,sp,-16
    8000090c:	e406                	sd	ra,8(sp)
    8000090e:	e022                	sd	s0,0(sp)
    80000910:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    80000912:	4601                	li	a2,0
    80000914:	aafff0ef          	jal	800003c2 <walk>
  if(pte == 0)
    80000918:	c901                	beqz	a0,80000928 <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    8000091a:	611c                	ld	a5,0(a0)
    8000091c:	9bbd                	andi	a5,a5,-17
    8000091e:	e11c                	sd	a5,0(a0)
}
    80000920:	60a2                	ld	ra,8(sp)
    80000922:	6402                	ld	s0,0(sp)
    80000924:	0141                	addi	sp,sp,16
    80000926:	8082                	ret
    panic("uvmclear");
    80000928:	00006517          	auipc	a0,0x6
    8000092c:	7c050513          	addi	a0,a0,1984 # 800070e8 <etext+0xe8>
    80000930:	21e050ef          	jal	80005b4e <panic>

0000000080000934 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    80000934:	c6dd                	beqz	a3,800009e2 <copyinstr+0xae>
{
    80000936:	715d                	addi	sp,sp,-80
    80000938:	e486                	sd	ra,72(sp)
    8000093a:	e0a2                	sd	s0,64(sp)
    8000093c:	fc26                	sd	s1,56(sp)
    8000093e:	f84a                	sd	s2,48(sp)
    80000940:	f44e                	sd	s3,40(sp)
    80000942:	f052                	sd	s4,32(sp)
    80000944:	ec56                	sd	s5,24(sp)
    80000946:	e85a                	sd	s6,16(sp)
    80000948:	e45e                	sd	s7,8(sp)
    8000094a:	0880                	addi	s0,sp,80
    8000094c:	8a2a                	mv	s4,a0
    8000094e:	8b2e                	mv	s6,a1
    80000950:	8bb2                	mv	s7,a2
    80000952:	8936                	mv	s2,a3
    va0 = PGROUNDDOWN(srcva);
    80000954:	7afd                	lui	s5,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    80000956:	6985                	lui	s3,0x1
    80000958:	a825                	j	80000990 <copyinstr+0x5c>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000095a:	00078023          	sb	zero,0(a5) # 1000 <_entry-0x7ffff000>
    8000095e:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80000960:	37fd                	addiw	a5,a5,-1
    80000962:	0007851b          	sext.w	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    80000966:	60a6                	ld	ra,72(sp)
    80000968:	6406                	ld	s0,64(sp)
    8000096a:	74e2                	ld	s1,56(sp)
    8000096c:	7942                	ld	s2,48(sp)
    8000096e:	79a2                	ld	s3,40(sp)
    80000970:	7a02                	ld	s4,32(sp)
    80000972:	6ae2                	ld	s5,24(sp)
    80000974:	6b42                	ld	s6,16(sp)
    80000976:	6ba2                	ld	s7,8(sp)
    80000978:	6161                	addi	sp,sp,80
    8000097a:	8082                	ret
    8000097c:	fff90713          	addi	a4,s2,-1 # fff <_entry-0x7ffff001>
    80000980:	9742                	add	a4,a4,a6
      --max;
    80000982:	40b70933          	sub	s2,a4,a1
    srcva = va0 + PGSIZE;
    80000986:	01348bb3          	add	s7,s1,s3
  while(got_null == 0 && max > 0){
    8000098a:	04e58463          	beq	a1,a4,800009d2 <copyinstr+0x9e>
{
    8000098e:	8b3e                	mv	s6,a5
    va0 = PGROUNDDOWN(srcva);
    80000990:	015bf4b3          	and	s1,s7,s5
    pa0 = walkaddr(pagetable, va0);
    80000994:	85a6                	mv	a1,s1
    80000996:	8552                	mv	a0,s4
    80000998:	ac5ff0ef          	jal	8000045c <walkaddr>
    if(pa0 == 0)
    8000099c:	cd0d                	beqz	a0,800009d6 <copyinstr+0xa2>
    n = PGSIZE - (srcva - va0);
    8000099e:	417486b3          	sub	a3,s1,s7
    800009a2:	96ce                	add	a3,a3,s3
    if(n > max)
    800009a4:	00d97363          	bgeu	s2,a3,800009aa <copyinstr+0x76>
    800009a8:	86ca                	mv	a3,s2
    char *p = (char *) (pa0 + (srcva - va0));
    800009aa:	955e                	add	a0,a0,s7
    800009ac:	8d05                	sub	a0,a0,s1
    while(n > 0){
    800009ae:	c695                	beqz	a3,800009da <copyinstr+0xa6>
    800009b0:	87da                	mv	a5,s6
    800009b2:	885a                	mv	a6,s6
      if(*p == '\0'){
    800009b4:	41650633          	sub	a2,a0,s6
    while(n > 0){
    800009b8:	96da                	add	a3,a3,s6
    800009ba:	85be                	mv	a1,a5
      if(*p == '\0'){
    800009bc:	00f60733          	add	a4,a2,a5
    800009c0:	00074703          	lbu	a4,0(a4)
    800009c4:	db59                	beqz	a4,8000095a <copyinstr+0x26>
        *dst = *p;
    800009c6:	00e78023          	sb	a4,0(a5)
      dst++;
    800009ca:	0785                	addi	a5,a5,1
    while(n > 0){
    800009cc:	fed797e3          	bne	a5,a3,800009ba <copyinstr+0x86>
    800009d0:	b775                	j	8000097c <copyinstr+0x48>
    800009d2:	4781                	li	a5,0
    800009d4:	b771                	j	80000960 <copyinstr+0x2c>
      return -1;
    800009d6:	557d                	li	a0,-1
    800009d8:	b779                	j	80000966 <copyinstr+0x32>
    srcva = va0 + PGSIZE;
    800009da:	6b85                	lui	s7,0x1
    800009dc:	9ba6                	add	s7,s7,s1
    800009de:	87da                	mv	a5,s6
    800009e0:	b77d                	j	8000098e <copyinstr+0x5a>
  int got_null = 0;
    800009e2:	4781                	li	a5,0
  if(got_null){
    800009e4:	37fd                	addiw	a5,a5,-1
    800009e6:	0007851b          	sext.w	a0,a5
}
    800009ea:	8082                	ret

00000000800009ec <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800009ec:	1141                	addi	sp,sp,-16
    800009ee:	e406                	sd	ra,8(sp)
    800009f0:	e022                	sd	s0,0(sp)
    800009f2:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800009f4:	4601                	li	a2,0
    800009f6:	9cdff0ef          	jal	800003c2 <walk>
  if (pte == 0) {
    800009fa:	c519                	beqz	a0,80000a08 <ismapped+0x1c>
    return 0;
  }
  if (*pte & PTE_V){
    800009fc:	6108                	ld	a0,0(a0)
    800009fe:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    80000a00:	60a2                	ld	ra,8(sp)
    80000a02:	6402                	ld	s0,0(sp)
    80000a04:	0141                	addi	sp,sp,16
    80000a06:	8082                	ret
    return 0;
    80000a08:	4501                	li	a0,0
    80000a0a:	bfdd                	j	80000a00 <ismapped+0x14>

0000000080000a0c <vmfault>:
{
    80000a0c:	715d                	addi	sp,sp,-80
    80000a0e:	e486                	sd	ra,72(sp)
    80000a10:	e0a2                	sd	s0,64(sp)
    80000a12:	fc26                	sd	s1,56(sp)
    80000a14:	f84a                	sd	s2,48(sp)
    80000a16:	f052                	sd	s4,32(sp)
    80000a18:	ec56                	sd	s5,24(sp)
    80000a1a:	0880                	addi	s0,sp,80
    80000a1c:	84aa                	mv	s1,a0
    80000a1e:	892e                	mv	s2,a1
    80000a20:	8ab2                	mv	s5,a2
  struct proc *p = myproc();
    80000a22:	46a000ef          	jal	80000e8c <myproc>
    80000a26:	8a2a                	mv	s4,a0
  va = PGROUNDDOWN(va);
    80000a28:	77fd                	lui	a5,0xfffff
    80000a2a:	00f97933          	and	s2,s2,a5
  if(ismapped(pagetable, va)) {
    80000a2e:	85ca                	mv	a1,s2
    80000a30:	8526                	mv	a0,s1
    80000a32:	fbbff0ef          	jal	800009ec <ismapped>
    80000a36:	14051a63          	bnez	a0,80000b8a <vmfault+0x17e>
    80000a3a:	f44e                	sd	s3,40(sp)
    80000a3c:	84aa                	mv	s1,a0
    80000a3e:	168a0793          	addi	a5,s4,360
  for (int i = 0; i < MAXVMA; i++) {
    80000a42:	45c1                	li	a1,16
    80000a44:	a041                	j	80000ac4 <vmfault+0xb8>
    80000a46:	79a2                	ld	s3,40(sp)
    80000a48:	a291                	j	80000b8c <vmfault+0x180>
          ( read && (p->vmas[i].prot & PROT_READ)  == 0)) {
    80000a4a:	00249793          	slli	a5,s1,0x2
    80000a4e:	97a6                	add	a5,a5,s1
    80000a50:	078e                	slli	a5,a5,0x3
    80000a52:	97d2                	add	a5,a5,s4
    80000a54:	1787a783          	lw	a5,376(a5) # fffffffffffff178 <end+0xffffffff7ffd1b60>
    80000a58:	8b85                	andi	a5,a5,1
        return 0;
    80000a5a:	4a81                	li	s5,0
          ( read && (p->vmas[i].prot & PROT_READ)  == 0)) {
    80000a5c:	ebc9                	bnez	a5,80000aee <vmfault+0xe2>
    80000a5e:	79a2                	ld	s3,40(sp)
    80000a60:	a235                	j	80000b8c <vmfault+0x180>
    80000a62:	e45e                	sd	s7,8(sp)
        uint file_off = p->vmas[i].off + off_in_map;
    80000a64:	00249b93          	slli	s7,s1,0x2
    80000a68:	9ba6                	add	s7,s7,s1
    80000a6a:	0b8e                	slli	s7,s7,0x3
    80000a6c:	9bd2                	add	s7,s7,s4
        uint64 off_in_map = (va - start);
    80000a6e:	413909b3          	sub	s3,s2,s3
        uint file_off = p->vmas[i].off + off_in_map;
    80000a72:	188ba783          	lw	a5,392(s7) # 1188 <_entry-0x7fffee78>
    80000a76:	013789bb          	addw	s3,a5,s3
        begin_op();
    80000a7a:	776020ef          	jal	800031f0 <begin_op>
        ilock(p->vmas[i].f->ip);
    80000a7e:	180bb783          	ld	a5,384(s7)
    80000a82:	6f88                	ld	a0,24(a5)
    80000a84:	583010ef          	jal	80002806 <ilock>
        nread = readi(p->vmas[i].f->ip, 0, pa, file_off, PGSIZE);
    80000a88:	180bb783          	ld	a5,384(s7)
    80000a8c:	6705                	lui	a4,0x1
    80000a8e:	86ce                	mv	a3,s3
    80000a90:	865a                	mv	a2,s6
    80000a92:	4581                	li	a1,0
    80000a94:	6f88                	ld	a0,24(a5)
    80000a96:	100020ef          	jal	80002b96 <readi>
        iunlock(p->vmas[i].f->ip);
    80000a9a:	180bb783          	ld	a5,384(s7)
    80000a9e:	6f88                	ld	a0,24(a5)
    80000aa0:	615010ef          	jal	800028b4 <iunlock>
        end_op();
    80000aa4:	7b6020ef          	jal	8000325a <end_op>
    80000aa8:	6ba2                	ld	s7,8(sp)
    80000aaa:	a88d                	j	80000b1c <vmfault+0x110>
        kfree((void*)pa);
    80000aac:	855a                	mv	a0,s6
    80000aae:	d6eff0ef          	jal	8000001c <kfree>
        return 0;
    80000ab2:	4a81                	li	s5,0
    80000ab4:	79a2                	ld	s3,40(sp)
    80000ab6:	6b42                	ld	s6,16(sp)
    80000ab8:	a8d1                	j	80000b8c <vmfault+0x180>
  for (int i = 0; i < MAXVMA; i++) {
    80000aba:	2485                	addiw	s1,s1,1
    80000abc:	02878793          	addi	a5,a5,40
    80000ac0:	08b48463          	beq	s1,a1,80000b48 <vmfault+0x13c>
    if (!p->vmas[i].used) continue;
    80000ac4:	53d8                	lw	a4,36(a5)
    80000ac6:	db75                	beqz	a4,80000aba <vmfault+0xae>
    uint64 start = p->vmas[i].start;
    80000ac8:	0007b983          	ld	s3,0(a5)
    if (va >= start && va < end) {
    80000acc:	ff3967e3          	bltu	s2,s3,80000aba <vmfault+0xae>
    uint64 end = start + p->vmas[i].length;
    80000ad0:	6798                	ld	a4,8(a5)
    80000ad2:	974e                	add	a4,a4,s3
    if (va >= start && va < end) {
    80000ad4:	fee973e3          	bgeu	s2,a4,80000aba <vmfault+0xae>
      if ((!read && (p->vmas[i].prot & PROT_WRITE) == 0) ||
    80000ad8:	f60a99e3          	bnez	s5,80000a4a <vmfault+0x3e>
    80000adc:	00249793          	slli	a5,s1,0x2
    80000ae0:	97a6                	add	a5,a5,s1
    80000ae2:	078e                	slli	a5,a5,0x3
    80000ae4:	97d2                	add	a5,a5,s4
    80000ae6:	1787a783          	lw	a5,376(a5)
    80000aea:	8b89                	andi	a5,a5,2
    80000aec:	dfa9                	beqz	a5,80000a46 <vmfault+0x3a>
    80000aee:	e85a                	sd	s6,16(sp)
      uint64 pa = (uint64)kalloc();
    80000af0:	e0eff0ef          	jal	800000fe <kalloc>
    80000af4:	8b2a                	mv	s6,a0
        return 0;
    80000af6:	4a81                	li	s5,0
      if (pa == 0)
    80000af8:	c15d                	beqz	a0,80000b9e <vmfault+0x192>
      uint64 pa = (uint64)kalloc();
    80000afa:	8aaa                	mv	s5,a0
      memset((void*)pa, 0, PGSIZE);
    80000afc:	6605                	lui	a2,0x1
    80000afe:	4581                	li	a1,0
    80000b00:	e4eff0ef          	jal	8000014e <memset>
      if (p->vmas[i].f && p->vmas[i].f->type == FD_INODE) {
    80000b04:	00249793          	slli	a5,s1,0x2
    80000b08:	97a6                	add	a5,a5,s1
    80000b0a:	078e                	slli	a5,a5,0x3
    80000b0c:	97d2                	add	a5,a5,s4
    80000b0e:	1807b783          	ld	a5,384(a5)
    80000b12:	c789                	beqz	a5,80000b1c <vmfault+0x110>
    80000b14:	4398                	lw	a4,0(a5)
    80000b16:	4789                	li	a5,2
    80000b18:	f4f705e3          	beq	a4,a5,80000a62 <vmfault+0x56>
      if (p->vmas[i].prot & PROT_WRITE)
    80000b1c:	00249793          	slli	a5,s1,0x2
    80000b20:	97a6                	add	a5,a5,s1
    80000b22:	078e                	slli	a5,a5,0x3
    80000b24:	97d2                	add	a5,a5,s4
    80000b26:	1787a783          	lw	a5,376(a5)
    80000b2a:	8b89                	andi	a5,a5,2
        perm |= PTE_W;
    80000b2c:	4759                	li	a4,22
      if (p->vmas[i].prot & PROT_WRITE)
    80000b2e:	e391                	bnez	a5,80000b32 <vmfault+0x126>
      int perm = PTE_U | PTE_R;
    80000b30:	4749                	li	a4,18
      if (mappages(p->pagetable, va, PGSIZE, pa, perm) != 0) {
    80000b32:	86da                	mv	a3,s6
    80000b34:	6605                	lui	a2,0x1
    80000b36:	85ca                	mv	a1,s2
    80000b38:	050a3503          	ld	a0,80(s4)
    80000b3c:	95fff0ef          	jal	8000049a <mappages>
    80000b40:	f535                	bnez	a0,80000aac <vmfault+0xa0>
    80000b42:	79a2                	ld	s3,40(sp)
    80000b44:	6b42                	ld	s6,16(sp)
    80000b46:	a099                	j	80000b8c <vmfault+0x180>
  if (va >= p->sz)
    80000b48:	048a3783          	ld	a5,72(s4)
    return 0;
    80000b4c:	4a81                	li	s5,0
  if (va >= p->sz)
    80000b4e:	00f96463          	bltu	s2,a5,80000b56 <vmfault+0x14a>
    80000b52:	79a2                	ld	s3,40(sp)
    80000b54:	a825                	j	80000b8c <vmfault+0x180>
  uint64 mem = (uint64)kalloc();
    80000b56:	da8ff0ef          	jal	800000fe <kalloc>
    80000b5a:	84aa                	mv	s1,a0
  if (mem == 0)
    80000b5c:	c521                	beqz	a0,80000ba4 <vmfault+0x198>
  uint64 mem = (uint64)kalloc();
    80000b5e:	8aaa                	mv	s5,a0
  memset((void*) mem, 0, PGSIZE);
    80000b60:	6605                	lui	a2,0x1
    80000b62:	4581                	li	a1,0
    80000b64:	deaff0ef          	jal	8000014e <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    80000b68:	4759                	li	a4,22
    80000b6a:	86a6                	mv	a3,s1
    80000b6c:	6605                	lui	a2,0x1
    80000b6e:	85ca                	mv	a1,s2
    80000b70:	050a3503          	ld	a0,80(s4)
    80000b74:	927ff0ef          	jal	8000049a <mappages>
    80000b78:	e119                	bnez	a0,80000b7e <vmfault+0x172>
    80000b7a:	79a2                	ld	s3,40(sp)
    80000b7c:	a801                	j	80000b8c <vmfault+0x180>
    kfree((void*)mem);
    80000b7e:	8526                	mv	a0,s1
    80000b80:	c9cff0ef          	jal	8000001c <kfree>
    return 0;
    80000b84:	4a81                	li	s5,0
    80000b86:	79a2                	ld	s3,40(sp)
    80000b88:	a011                	j	80000b8c <vmfault+0x180>
    return 0;
    80000b8a:	4a81                	li	s5,0
}
    80000b8c:	8556                	mv	a0,s5
    80000b8e:	60a6                	ld	ra,72(sp)
    80000b90:	6406                	ld	s0,64(sp)
    80000b92:	74e2                	ld	s1,56(sp)
    80000b94:	7942                	ld	s2,48(sp)
    80000b96:	7a02                	ld	s4,32(sp)
    80000b98:	6ae2                	ld	s5,24(sp)
    80000b9a:	6161                	addi	sp,sp,80
    80000b9c:	8082                	ret
    80000b9e:	79a2                	ld	s3,40(sp)
    80000ba0:	6b42                	ld	s6,16(sp)
    80000ba2:	b7ed                	j	80000b8c <vmfault+0x180>
    80000ba4:	79a2                	ld	s3,40(sp)
    80000ba6:	b7dd                	j	80000b8c <vmfault+0x180>

0000000080000ba8 <copyout>:
  while(len > 0){
    80000ba8:	c2cd                	beqz	a3,80000c4a <copyout+0xa2>
{
    80000baa:	711d                	addi	sp,sp,-96
    80000bac:	ec86                	sd	ra,88(sp)
    80000bae:	e8a2                	sd	s0,80(sp)
    80000bb0:	e4a6                	sd	s1,72(sp)
    80000bb2:	f852                	sd	s4,48(sp)
    80000bb4:	f05a                	sd	s6,32(sp)
    80000bb6:	ec5e                	sd	s7,24(sp)
    80000bb8:	e862                	sd	s8,16(sp)
    80000bba:	1080                	addi	s0,sp,96
    80000bbc:	8c2a                	mv	s8,a0
    80000bbe:	8b2e                	mv	s6,a1
    80000bc0:	8bb2                	mv	s7,a2
    80000bc2:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(dstva);
    80000bc4:	74fd                	lui	s1,0xfffff
    80000bc6:	8ced                	and	s1,s1,a1
    if(va0 >= MAXVA)
    80000bc8:	57fd                	li	a5,-1
    80000bca:	83e9                	srli	a5,a5,0x1a
    80000bcc:	0897e163          	bltu	a5,s1,80000c4e <copyout+0xa6>
    80000bd0:	e0ca                	sd	s2,64(sp)
    80000bd2:	fc4e                	sd	s3,56(sp)
    80000bd4:	f456                	sd	s5,40(sp)
    80000bd6:	e466                	sd	s9,8(sp)
    80000bd8:	e06a                	sd	s10,0(sp)
    80000bda:	6d05                	lui	s10,0x1
    80000bdc:	8cbe                	mv	s9,a5
    80000bde:	a015                	j	80000c02 <copyout+0x5a>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    80000be0:	409b0533          	sub	a0,s6,s1
    80000be4:	0009861b          	sext.w	a2,s3
    80000be8:	85de                	mv	a1,s7
    80000bea:	954a                	add	a0,a0,s2
    80000bec:	dbeff0ef          	jal	800001aa <memmove>
    len -= n;
    80000bf0:	413a0a33          	sub	s4,s4,s3
    src += n;
    80000bf4:	9bce                	add	s7,s7,s3
  while(len > 0){
    80000bf6:	040a0363          	beqz	s4,80000c3c <copyout+0x94>
    if(va0 >= MAXVA)
    80000bfa:	055cec63          	bltu	s9,s5,80000c52 <copyout+0xaa>
    80000bfe:	84d6                	mv	s1,s5
    80000c00:	8b56                	mv	s6,s5
    pa0 = walkaddr(pagetable, va0);
    80000c02:	85a6                	mv	a1,s1
    80000c04:	8562                	mv	a0,s8
    80000c06:	857ff0ef          	jal	8000045c <walkaddr>
    80000c0a:	892a                	mv	s2,a0
    if(pa0 == 0) {
    80000c0c:	e901                	bnez	a0,80000c1c <copyout+0x74>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80000c0e:	4601                	li	a2,0
    80000c10:	85a6                	mv	a1,s1
    80000c12:	8562                	mv	a0,s8
    80000c14:	df9ff0ef          	jal	80000a0c <vmfault>
    80000c18:	892a                	mv	s2,a0
    80000c1a:	c139                	beqz	a0,80000c60 <copyout+0xb8>
    pte = walk(pagetable, va0, 0);
    80000c1c:	4601                	li	a2,0
    80000c1e:	85a6                	mv	a1,s1
    80000c20:	8562                	mv	a0,s8
    80000c22:	fa0ff0ef          	jal	800003c2 <walk>
    if((*pte & PTE_W) == 0)
    80000c26:	611c                	ld	a5,0(a0)
    80000c28:	8b91                	andi	a5,a5,4
    80000c2a:	c3b1                	beqz	a5,80000c6e <copyout+0xc6>
    n = PGSIZE - (dstva - va0);
    80000c2c:	01a48ab3          	add	s5,s1,s10
    80000c30:	416a89b3          	sub	s3,s5,s6
    if(n > len)
    80000c34:	fb3a76e3          	bgeu	s4,s3,80000be0 <copyout+0x38>
    80000c38:	89d2                	mv	s3,s4
    80000c3a:	b75d                	j	80000be0 <copyout+0x38>
  return 0;
    80000c3c:	4501                	li	a0,0
    80000c3e:	6906                	ld	s2,64(sp)
    80000c40:	79e2                	ld	s3,56(sp)
    80000c42:	7aa2                	ld	s5,40(sp)
    80000c44:	6ca2                	ld	s9,8(sp)
    80000c46:	6d02                	ld	s10,0(sp)
    80000c48:	a80d                	j	80000c7a <copyout+0xd2>
    80000c4a:	4501                	li	a0,0
}
    80000c4c:	8082                	ret
      return -1;
    80000c4e:	557d                	li	a0,-1
    80000c50:	a02d                	j	80000c7a <copyout+0xd2>
    80000c52:	557d                	li	a0,-1
    80000c54:	6906                	ld	s2,64(sp)
    80000c56:	79e2                	ld	s3,56(sp)
    80000c58:	7aa2                	ld	s5,40(sp)
    80000c5a:	6ca2                	ld	s9,8(sp)
    80000c5c:	6d02                	ld	s10,0(sp)
    80000c5e:	a831                	j	80000c7a <copyout+0xd2>
        return -1;
    80000c60:	557d                	li	a0,-1
    80000c62:	6906                	ld	s2,64(sp)
    80000c64:	79e2                	ld	s3,56(sp)
    80000c66:	7aa2                	ld	s5,40(sp)
    80000c68:	6ca2                	ld	s9,8(sp)
    80000c6a:	6d02                	ld	s10,0(sp)
    80000c6c:	a039                	j	80000c7a <copyout+0xd2>
      return -1;
    80000c6e:	557d                	li	a0,-1
    80000c70:	6906                	ld	s2,64(sp)
    80000c72:	79e2                	ld	s3,56(sp)
    80000c74:	7aa2                	ld	s5,40(sp)
    80000c76:	6ca2                	ld	s9,8(sp)
    80000c78:	6d02                	ld	s10,0(sp)
}
    80000c7a:	60e6                	ld	ra,88(sp)
    80000c7c:	6446                	ld	s0,80(sp)
    80000c7e:	64a6                	ld	s1,72(sp)
    80000c80:	7a42                	ld	s4,48(sp)
    80000c82:	7b02                	ld	s6,32(sp)
    80000c84:	6be2                	ld	s7,24(sp)
    80000c86:	6c42                	ld	s8,16(sp)
    80000c88:	6125                	addi	sp,sp,96
    80000c8a:	8082                	ret

0000000080000c8c <copyin>:
  while(len > 0){
    80000c8c:	c6c9                	beqz	a3,80000d16 <copyin+0x8a>
{
    80000c8e:	715d                	addi	sp,sp,-80
    80000c90:	e486                	sd	ra,72(sp)
    80000c92:	e0a2                	sd	s0,64(sp)
    80000c94:	fc26                	sd	s1,56(sp)
    80000c96:	f84a                	sd	s2,48(sp)
    80000c98:	f44e                	sd	s3,40(sp)
    80000c9a:	f052                	sd	s4,32(sp)
    80000c9c:	ec56                	sd	s5,24(sp)
    80000c9e:	e85a                	sd	s6,16(sp)
    80000ca0:	e45e                	sd	s7,8(sp)
    80000ca2:	e062                	sd	s8,0(sp)
    80000ca4:	0880                	addi	s0,sp,80
    80000ca6:	8baa                	mv	s7,a0
    80000ca8:	8aae                	mv	s5,a1
    80000caa:	8932                	mv	s2,a2
    80000cac:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    80000cae:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80000cb0:	6b05                	lui	s6,0x1
    80000cb2:	a035                	j	80000cde <copyin+0x52>
    80000cb4:	412984b3          	sub	s1,s3,s2
    80000cb8:	94da                	add	s1,s1,s6
    if(n > len)
    80000cba:	009a7363          	bgeu	s4,s1,80000cc0 <copyin+0x34>
    80000cbe:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    80000cc0:	413905b3          	sub	a1,s2,s3
    80000cc4:	0004861b          	sext.w	a2,s1
    80000cc8:	95aa                	add	a1,a1,a0
    80000cca:	8556                	mv	a0,s5
    80000ccc:	cdeff0ef          	jal	800001aa <memmove>
    len -= n;
    80000cd0:	409a0a33          	sub	s4,s4,s1
    dst += n;
    80000cd4:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    80000cd6:	01698933          	add	s2,s3,s6
  while(len > 0){
    80000cda:	020a0163          	beqz	s4,80000cfc <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    80000cde:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    80000ce2:	85ce                	mv	a1,s3
    80000ce4:	855e                	mv	a0,s7
    80000ce6:	f76ff0ef          	jal	8000045c <walkaddr>
    if(pa0 == 0) {
    80000cea:	f569                	bnez	a0,80000cb4 <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80000cec:	4601                	li	a2,0
    80000cee:	85ce                	mv	a1,s3
    80000cf0:	855e                	mv	a0,s7
    80000cf2:	d1bff0ef          	jal	80000a0c <vmfault>
    80000cf6:	fd5d                	bnez	a0,80000cb4 <copyin+0x28>
        return -1;
    80000cf8:	557d                	li	a0,-1
    80000cfa:	a011                	j	80000cfe <copyin+0x72>
  return 0;
    80000cfc:	4501                	li	a0,0
}
    80000cfe:	60a6                	ld	ra,72(sp)
    80000d00:	6406                	ld	s0,64(sp)
    80000d02:	74e2                	ld	s1,56(sp)
    80000d04:	7942                	ld	s2,48(sp)
    80000d06:	79a2                	ld	s3,40(sp)
    80000d08:	7a02                	ld	s4,32(sp)
    80000d0a:	6ae2                	ld	s5,24(sp)
    80000d0c:	6b42                	ld	s6,16(sp)
    80000d0e:	6ba2                	ld	s7,8(sp)
    80000d10:	6c02                	ld	s8,0(sp)
    80000d12:	6161                	addi	sp,sp,80
    80000d14:	8082                	ret
  return 0;
    80000d16:	4501                	li	a0,0
}
    80000d18:	8082                	ret

0000000080000d1a <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    80000d1a:	7139                	addi	sp,sp,-64
    80000d1c:	fc06                	sd	ra,56(sp)
    80000d1e:	f822                	sd	s0,48(sp)
    80000d20:	f426                	sd	s1,40(sp)
    80000d22:	f04a                	sd	s2,32(sp)
    80000d24:	ec4e                	sd	s3,24(sp)
    80000d26:	e852                	sd	s4,16(sp)
    80000d28:	e456                	sd	s5,8(sp)
    80000d2a:	e05a                	sd	s6,0(sp)
    80000d2c:	0080                	addi	s0,sp,64
    80000d2e:	8a2a                	mv	s4,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    80000d30:	0000a497          	auipc	s1,0xa
    80000d34:	a3048493          	addi	s1,s1,-1488 # 8000a760 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    80000d38:	8b26                	mv	s6,s1
    80000d3a:	39581937          	lui	s2,0x39581
    80000d3e:	0912                	slli	s2,s2,0x4
    80000d40:	62590913          	addi	s2,s2,1573 # 39581625 <_entry-0x46a7e9db>
    80000d44:	0932                	slli	s2,s2,0xc
    80000d46:	dd390913          	addi	s2,s2,-557
    80000d4a:	093e                	slli	s2,s2,0xf
    80000d4c:	8d590913          	addi	s2,s2,-1835
    80000d50:	040009b7          	lui	s3,0x4000
    80000d54:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80000d56:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80000d58:	00019a97          	auipc	s5,0x19
    80000d5c:	408a8a93          	addi	s5,s5,1032 # 8001a160 <tickslock>
    char *pa = kalloc();
    80000d60:	b9eff0ef          	jal	800000fe <kalloc>
    80000d64:	862a                	mv	a2,a0
    if(pa == 0)
    80000d66:	cd15                	beqz	a0,80000da2 <proc_mapstacks+0x88>
    uint64 va = KSTACK((int) (p - proc));
    80000d68:	416485b3          	sub	a1,s1,s6
    80000d6c:	858d                	srai	a1,a1,0x3
    80000d6e:	032585b3          	mul	a1,a1,s2
    80000d72:	2585                	addiw	a1,a1,1
    80000d74:	00d5959b          	slliw	a1,a1,0xd
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80000d78:	4719                	li	a4,6
    80000d7a:	6685                	lui	a3,0x1
    80000d7c:	40b985b3          	sub	a1,s3,a1
    80000d80:	8552                	mv	a0,s4
    80000d82:	fc8ff0ef          	jal	8000054a <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80000d86:	3e848493          	addi	s1,s1,1000
    80000d8a:	fd549be3          	bne	s1,s5,80000d60 <proc_mapstacks+0x46>
  }
}
    80000d8e:	70e2                	ld	ra,56(sp)
    80000d90:	7442                	ld	s0,48(sp)
    80000d92:	74a2                	ld	s1,40(sp)
    80000d94:	7902                	ld	s2,32(sp)
    80000d96:	69e2                	ld	s3,24(sp)
    80000d98:	6a42                	ld	s4,16(sp)
    80000d9a:	6aa2                	ld	s5,8(sp)
    80000d9c:	6b02                	ld	s6,0(sp)
    80000d9e:	6121                	addi	sp,sp,64
    80000da0:	8082                	ret
      panic("kalloc");
    80000da2:	00006517          	auipc	a0,0x6
    80000da6:	35650513          	addi	a0,a0,854 # 800070f8 <etext+0xf8>
    80000daa:	5a5040ef          	jal	80005b4e <panic>

0000000080000dae <procinit>:

// initialize the proc table.
void
procinit(void)
{
    80000dae:	7139                	addi	sp,sp,-64
    80000db0:	fc06                	sd	ra,56(sp)
    80000db2:	f822                	sd	s0,48(sp)
    80000db4:	f426                	sd	s1,40(sp)
    80000db6:	f04a                	sd	s2,32(sp)
    80000db8:	ec4e                	sd	s3,24(sp)
    80000dba:	e852                	sd	s4,16(sp)
    80000dbc:	e456                	sd	s5,8(sp)
    80000dbe:	e05a                	sd	s6,0(sp)
    80000dc0:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80000dc2:	00006597          	auipc	a1,0x6
    80000dc6:	33e58593          	addi	a1,a1,830 # 80007100 <etext+0x100>
    80000dca:	00009517          	auipc	a0,0x9
    80000dce:	56650513          	addi	a0,a0,1382 # 8000a330 <pid_lock>
    80000dd2:	7b9040ef          	jal	80005d8a <initlock>
  initlock(&wait_lock, "wait_lock");
    80000dd6:	00006597          	auipc	a1,0x6
    80000dda:	33258593          	addi	a1,a1,818 # 80007108 <etext+0x108>
    80000dde:	00009517          	auipc	a0,0x9
    80000de2:	56a50513          	addi	a0,a0,1386 # 8000a348 <wait_lock>
    80000de6:	7a5040ef          	jal	80005d8a <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    80000dea:	0000a497          	auipc	s1,0xa
    80000dee:	97648493          	addi	s1,s1,-1674 # 8000a760 <proc>
      initlock(&p->lock, "proc");
    80000df2:	00006b17          	auipc	s6,0x6
    80000df6:	326b0b13          	addi	s6,s6,806 # 80007118 <etext+0x118>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    80000dfa:	8aa6                	mv	s5,s1
    80000dfc:	39581937          	lui	s2,0x39581
    80000e00:	0912                	slli	s2,s2,0x4
    80000e02:	62590913          	addi	s2,s2,1573 # 39581625 <_entry-0x46a7e9db>
    80000e06:	0932                	slli	s2,s2,0xc
    80000e08:	dd390913          	addi	s2,s2,-557
    80000e0c:	093e                	slli	s2,s2,0xf
    80000e0e:	8d590913          	addi	s2,s2,-1835
    80000e12:	040009b7          	lui	s3,0x4000
    80000e16:	19fd                	addi	s3,s3,-1 # 3ffffff <_entry-0x7c000001>
    80000e18:	09b2                	slli	s3,s3,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    80000e1a:	00019a17          	auipc	s4,0x19
    80000e1e:	346a0a13          	addi	s4,s4,838 # 8001a160 <tickslock>
      initlock(&p->lock, "proc");
    80000e22:	85da                	mv	a1,s6
    80000e24:	8526                	mv	a0,s1
    80000e26:	765040ef          	jal	80005d8a <initlock>
      p->state = UNUSED;
    80000e2a:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    80000e2e:	415487b3          	sub	a5,s1,s5
    80000e32:	878d                	srai	a5,a5,0x3
    80000e34:	032787b3          	mul	a5,a5,s2
    80000e38:	2785                	addiw	a5,a5,1
    80000e3a:	00d7979b          	slliw	a5,a5,0xd
    80000e3e:	40f987b3          	sub	a5,s3,a5
    80000e42:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    80000e44:	3e848493          	addi	s1,s1,1000
    80000e48:	fd449de3          	bne	s1,s4,80000e22 <procinit+0x74>
  }
}
    80000e4c:	70e2                	ld	ra,56(sp)
    80000e4e:	7442                	ld	s0,48(sp)
    80000e50:	74a2                	ld	s1,40(sp)
    80000e52:	7902                	ld	s2,32(sp)
    80000e54:	69e2                	ld	s3,24(sp)
    80000e56:	6a42                	ld	s4,16(sp)
    80000e58:	6aa2                	ld	s5,8(sp)
    80000e5a:	6b02                	ld	s6,0(sp)
    80000e5c:	6121                	addi	sp,sp,64
    80000e5e:	8082                	ret

0000000080000e60 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80000e60:	1141                	addi	sp,sp,-16
    80000e62:	e422                	sd	s0,8(sp)
    80000e64:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80000e66:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80000e68:	2501                	sext.w	a0,a0
    80000e6a:	6422                	ld	s0,8(sp)
    80000e6c:	0141                	addi	sp,sp,16
    80000e6e:	8082                	ret

0000000080000e70 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80000e70:	1141                	addi	sp,sp,-16
    80000e72:	e422                	sd	s0,8(sp)
    80000e74:	0800                	addi	s0,sp,16
    80000e76:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80000e78:	2781                	sext.w	a5,a5
    80000e7a:	079e                	slli	a5,a5,0x7
  return c;
}
    80000e7c:	00009517          	auipc	a0,0x9
    80000e80:	4e450513          	addi	a0,a0,1252 # 8000a360 <cpus>
    80000e84:	953e                	add	a0,a0,a5
    80000e86:	6422                	ld	s0,8(sp)
    80000e88:	0141                	addi	sp,sp,16
    80000e8a:	8082                	ret

0000000080000e8c <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80000e8c:	1101                	addi	sp,sp,-32
    80000e8e:	ec06                	sd	ra,24(sp)
    80000e90:	e822                	sd	s0,16(sp)
    80000e92:	e426                	sd	s1,8(sp)
    80000e94:	1000                	addi	s0,sp,32
  push_off();
    80000e96:	735040ef          	jal	80005dca <push_off>
    80000e9a:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80000e9c:	2781                	sext.w	a5,a5
    80000e9e:	079e                	slli	a5,a5,0x7
    80000ea0:	00009717          	auipc	a4,0x9
    80000ea4:	49070713          	addi	a4,a4,1168 # 8000a330 <pid_lock>
    80000ea8:	97ba                	add	a5,a5,a4
    80000eaa:	7b84                	ld	s1,48(a5)
  pop_off();
    80000eac:	7a3040ef          	jal	80005e4e <pop_off>
  return p;
}
    80000eb0:	8526                	mv	a0,s1
    80000eb2:	60e2                	ld	ra,24(sp)
    80000eb4:	6442                	ld	s0,16(sp)
    80000eb6:	64a2                	ld	s1,8(sp)
    80000eb8:	6105                	addi	sp,sp,32
    80000eba:	8082                	ret

0000000080000ebc <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80000ebc:	7179                	addi	sp,sp,-48
    80000ebe:	f406                	sd	ra,40(sp)
    80000ec0:	f022                	sd	s0,32(sp)
    80000ec2:	ec26                	sd	s1,24(sp)
    80000ec4:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80000ec6:	fc7ff0ef          	jal	80000e8c <myproc>
    80000eca:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80000ecc:	7d7040ef          	jal	80005ea2 <release>

  if (first) {
    80000ed0:	00009797          	auipc	a5,0x9
    80000ed4:	3e07a783          	lw	a5,992(a5) # 8000a2b0 <first.1>
    80000ed8:	cf8d                	beqz	a5,80000f12 <forkret+0x56>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80000eda:	4505                	li	a0,1
    80000edc:	41f010ef          	jal	80002afa <fsinit>

    first = 0;
    80000ee0:	00009797          	auipc	a5,0x9
    80000ee4:	3c07a823          	sw	zero,976(a5) # 8000a2b0 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80000ee8:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    80000eec:	00006517          	auipc	a0,0x6
    80000ef0:	23450513          	addi	a0,a0,564 # 80007120 <etext+0x120>
    80000ef4:	fca43823          	sd	a0,-48(s0)
    80000ef8:	fc043c23          	sd	zero,-40(s0)
    80000efc:	fd040593          	addi	a1,s0,-48
    80000f00:	4fb020ef          	jal	80003bfa <kexec>
    80000f04:	6cbc                	ld	a5,88(s1)
    80000f06:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80000f08:	6cbc                	ld	a5,88(s1)
    80000f0a:	7bb8                	ld	a4,112(a5)
    80000f0c:	57fd                	li	a5,-1
    80000f0e:	02f70d63          	beq	a4,a5,80000f48 <forkret+0x8c>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80000f12:	335000ef          	jal	80001a46 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80000f16:	68a8                	ld	a0,80(s1)
    80000f18:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80000f1a:	04000737          	lui	a4,0x4000
    80000f1e:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80000f20:	0732                	slli	a4,a4,0xc
    80000f22:	00005797          	auipc	a5,0x5
    80000f26:	17a78793          	addi	a5,a5,378 # 8000609c <userret>
    80000f2a:	00005697          	auipc	a3,0x5
    80000f2e:	0d668693          	addi	a3,a3,214 # 80006000 <_trampoline>
    80000f32:	8f95                	sub	a5,a5,a3
    80000f34:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80000f36:	577d                	li	a4,-1
    80000f38:	177e                	slli	a4,a4,0x3f
    80000f3a:	8d59                	or	a0,a0,a4
    80000f3c:	9782                	jalr	a5
}
    80000f3e:	70a2                	ld	ra,40(sp)
    80000f40:	7402                	ld	s0,32(sp)
    80000f42:	64e2                	ld	s1,24(sp)
    80000f44:	6145                	addi	sp,sp,48
    80000f46:	8082                	ret
      panic("exec");
    80000f48:	00006517          	auipc	a0,0x6
    80000f4c:	1e050513          	addi	a0,a0,480 # 80007128 <etext+0x128>
    80000f50:	3ff040ef          	jal	80005b4e <panic>

0000000080000f54 <allocpid>:
{
    80000f54:	1101                	addi	sp,sp,-32
    80000f56:	ec06                	sd	ra,24(sp)
    80000f58:	e822                	sd	s0,16(sp)
    80000f5a:	e426                	sd	s1,8(sp)
    80000f5c:	e04a                	sd	s2,0(sp)
    80000f5e:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80000f60:	00009917          	auipc	s2,0x9
    80000f64:	3d090913          	addi	s2,s2,976 # 8000a330 <pid_lock>
    80000f68:	854a                	mv	a0,s2
    80000f6a:	6a1040ef          	jal	80005e0a <acquire>
  pid = nextpid;
    80000f6e:	00009797          	auipc	a5,0x9
    80000f72:	34678793          	addi	a5,a5,838 # 8000a2b4 <nextpid>
    80000f76:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80000f78:	0014871b          	addiw	a4,s1,1
    80000f7c:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80000f7e:	854a                	mv	a0,s2
    80000f80:	723040ef          	jal	80005ea2 <release>
}
    80000f84:	8526                	mv	a0,s1
    80000f86:	60e2                	ld	ra,24(sp)
    80000f88:	6442                	ld	s0,16(sp)
    80000f8a:	64a2                	ld	s1,8(sp)
    80000f8c:	6902                	ld	s2,0(sp)
    80000f8e:	6105                	addi	sp,sp,32
    80000f90:	8082                	ret

0000000080000f92 <proc_pagetable>:
{
    80000f92:	1101                	addi	sp,sp,-32
    80000f94:	ec06                	sd	ra,24(sp)
    80000f96:	e822                	sd	s0,16(sp)
    80000f98:	e426                	sd	s1,8(sp)
    80000f9a:	e04a                	sd	s2,0(sp)
    80000f9c:	1000                	addi	s0,sp,32
    80000f9e:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80000fa0:	ea0ff0ef          	jal	80000640 <uvmcreate>
    80000fa4:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80000fa6:	cd05                	beqz	a0,80000fde <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80000fa8:	4729                	li	a4,10
    80000faa:	00005697          	auipc	a3,0x5
    80000fae:	05668693          	addi	a3,a3,86 # 80006000 <_trampoline>
    80000fb2:	6605                	lui	a2,0x1
    80000fb4:	040005b7          	lui	a1,0x4000
    80000fb8:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80000fba:	05b2                	slli	a1,a1,0xc
    80000fbc:	cdeff0ef          	jal	8000049a <mappages>
    80000fc0:	02054663          	bltz	a0,80000fec <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80000fc4:	4719                	li	a4,6
    80000fc6:	05893683          	ld	a3,88(s2)
    80000fca:	6605                	lui	a2,0x1
    80000fcc:	020005b7          	lui	a1,0x2000
    80000fd0:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80000fd2:	05b6                	slli	a1,a1,0xd
    80000fd4:	8526                	mv	a0,s1
    80000fd6:	cc4ff0ef          	jal	8000049a <mappages>
    80000fda:	00054f63          	bltz	a0,80000ff8 <proc_pagetable+0x66>
}
    80000fde:	8526                	mv	a0,s1
    80000fe0:	60e2                	ld	ra,24(sp)
    80000fe2:	6442                	ld	s0,16(sp)
    80000fe4:	64a2                	ld	s1,8(sp)
    80000fe6:	6902                	ld	s2,0(sp)
    80000fe8:	6105                	addi	sp,sp,32
    80000fea:	8082                	ret
    uvmfree(pagetable, 0);
    80000fec:	4581                	li	a1,0
    80000fee:	8526                	mv	a0,s1
    80000ff0:	84bff0ef          	jal	8000083a <uvmfree>
    return 0;
    80000ff4:	4481                	li	s1,0
    80000ff6:	b7e5                	j	80000fde <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80000ff8:	4681                	li	a3,0
    80000ffa:	4605                	li	a2,1
    80000ffc:	040005b7          	lui	a1,0x4000
    80001000:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001002:	05b2                	slli	a1,a1,0xc
    80001004:	8526                	mv	a0,s1
    80001006:	e60ff0ef          	jal	80000666 <uvmunmap>
    uvmfree(pagetable, 0);
    8000100a:	4581                	li	a1,0
    8000100c:	8526                	mv	a0,s1
    8000100e:	82dff0ef          	jal	8000083a <uvmfree>
    return 0;
    80001012:	4481                	li	s1,0
    80001014:	b7e9                	j	80000fde <proc_pagetable+0x4c>

0000000080001016 <proc_freepagetable>:
{
    80001016:	1101                	addi	sp,sp,-32
    80001018:	ec06                	sd	ra,24(sp)
    8000101a:	e822                	sd	s0,16(sp)
    8000101c:	e426                	sd	s1,8(sp)
    8000101e:	e04a                	sd	s2,0(sp)
    80001020:	1000                	addi	s0,sp,32
    80001022:	84aa                	mv	s1,a0
    80001024:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001026:	4681                	li	a3,0
    80001028:	4605                	li	a2,1
    8000102a:	040005b7          	lui	a1,0x4000
    8000102e:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001030:	05b2                	slli	a1,a1,0xc
    80001032:	e34ff0ef          	jal	80000666 <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001036:	4681                	li	a3,0
    80001038:	4605                	li	a2,1
    8000103a:	020005b7          	lui	a1,0x2000
    8000103e:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001040:	05b6                	slli	a1,a1,0xd
    80001042:	8526                	mv	a0,s1
    80001044:	e22ff0ef          	jal	80000666 <uvmunmap>
  uvmfree(pagetable, sz);
    80001048:	85ca                	mv	a1,s2
    8000104a:	8526                	mv	a0,s1
    8000104c:	feeff0ef          	jal	8000083a <uvmfree>
}
    80001050:	60e2                	ld	ra,24(sp)
    80001052:	6442                	ld	s0,16(sp)
    80001054:	64a2                	ld	s1,8(sp)
    80001056:	6902                	ld	s2,0(sp)
    80001058:	6105                	addi	sp,sp,32
    8000105a:	8082                	ret

000000008000105c <freeproc>:
{
    8000105c:	1101                	addi	sp,sp,-32
    8000105e:	ec06                	sd	ra,24(sp)
    80001060:	e822                	sd	s0,16(sp)
    80001062:	e426                	sd	s1,8(sp)
    80001064:	1000                	addi	s0,sp,32
    80001066:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001068:	6d28                	ld	a0,88(a0)
    8000106a:	c119                	beqz	a0,80001070 <freeproc+0x14>
    kfree((void*)p->trapframe);
    8000106c:	fb1fe0ef          	jal	8000001c <kfree>
  p->trapframe = 0;
    80001070:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001074:	68a8                	ld	a0,80(s1)
    80001076:	c501                	beqz	a0,8000107e <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001078:	64ac                	ld	a1,72(s1)
    8000107a:	f9dff0ef          	jal	80001016 <proc_freepagetable>
  p->pagetable = 0;
    8000107e:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001082:	0404b423          	sd	zero,72(s1)
  p->pid = 0;
    80001086:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    8000108a:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    8000108e:	14048c23          	sb	zero,344(s1)
  p->chan = 0;
    80001092:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001096:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    8000109a:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    8000109e:	0004ac23          	sw	zero,24(s1)
}
    800010a2:	60e2                	ld	ra,24(sp)
    800010a4:	6442                	ld	s0,16(sp)
    800010a6:	64a2                	ld	s1,8(sp)
    800010a8:	6105                	addi	sp,sp,32
    800010aa:	8082                	ret

00000000800010ac <allocproc>:
{
    800010ac:	1101                	addi	sp,sp,-32
    800010ae:	ec06                	sd	ra,24(sp)
    800010b0:	e822                	sd	s0,16(sp)
    800010b2:	e426                	sd	s1,8(sp)
    800010b4:	e04a                	sd	s2,0(sp)
    800010b6:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    800010b8:	00009497          	auipc	s1,0x9
    800010bc:	6a848493          	addi	s1,s1,1704 # 8000a760 <proc>
    800010c0:	00019917          	auipc	s2,0x19
    800010c4:	0a090913          	addi	s2,s2,160 # 8001a160 <tickslock>
    acquire(&p->lock);
    800010c8:	8526                	mv	a0,s1
    800010ca:	541040ef          	jal	80005e0a <acquire>
    if(p->state == UNUSED) {
    800010ce:	4c9c                	lw	a5,24(s1)
    800010d0:	cb91                	beqz	a5,800010e4 <allocproc+0x38>
      release(&p->lock);
    800010d2:	8526                	mv	a0,s1
    800010d4:	5cf040ef          	jal	80005ea2 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    800010d8:	3e848493          	addi	s1,s1,1000
    800010dc:	ff2496e3          	bne	s1,s2,800010c8 <allocproc+0x1c>
  return 0;
    800010e0:	4481                	li	s1,0
    800010e2:	a0bd                	j	80001150 <allocproc+0xa4>
  p->pid = allocpid();
    800010e4:	e71ff0ef          	jal	80000f54 <allocpid>
    800010e8:	d888                	sw	a0,48(s1)
  p->state = USED;
    800010ea:	4785                	li	a5,1
    800010ec:	cc9c                	sw	a5,24(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    800010ee:	810ff0ef          	jal	800000fe <kalloc>
    800010f2:	892a                	mv	s2,a0
    800010f4:	eca8                	sd	a0,88(s1)
    800010f6:	c525                	beqz	a0,8000115e <allocproc+0xb2>
  p->pagetable = proc_pagetable(p);
    800010f8:	8526                	mv	a0,s1
    800010fa:	e99ff0ef          	jal	80000f92 <proc_pagetable>
    800010fe:	892a                	mv	s2,a0
    80001100:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001102:	c535                	beqz	a0,8000116e <allocproc+0xc2>
  memset(&p->context, 0, sizeof(p->context));
    80001104:	07000613          	li	a2,112
    80001108:	4581                	li	a1,0
    8000110a:	06048513          	addi	a0,s1,96
    8000110e:	840ff0ef          	jal	8000014e <memset>
  p->context.ra = (uint64)forkret;
    80001112:	00000797          	auipc	a5,0x0
    80001116:	daa78793          	addi	a5,a5,-598 # 80000ebc <forkret>
    8000111a:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    8000111c:	60bc                	ld	a5,64(s1)
    8000111e:	6705                	lui	a4,0x1
    80001120:	97ba                	add	a5,a5,a4
    80001122:	f4bc                	sd	a5,104(s1)
  for (int i = 0; i < MAXVMA; i++) {
    80001124:	16848793          	addi	a5,s1,360
    80001128:	3e848713          	addi	a4,s1,1000
    p->vmas[i].used = 0;
    8000112c:	0207a223          	sw	zero,36(a5)
    p->vmas[i].start = 0;
    80001130:	0007b023          	sd	zero,0(a5)
    p->vmas[i].length = 0;
    80001134:	0007b423          	sd	zero,8(a5)
    p->vmas[i].prot = 0;
    80001138:	0007a823          	sw	zero,16(a5)
    p->vmas[i].flags = 0;
    8000113c:	0007aa23          	sw	zero,20(a5)
    p->vmas[i].f = 0;
    80001140:	0007bc23          	sd	zero,24(a5)
    p->vmas[i].off = 0;
    80001144:	0207a023          	sw	zero,32(a5)
  for (int i = 0; i < MAXVMA; i++) {
    80001148:	02878793          	addi	a5,a5,40
    8000114c:	fee790e3          	bne	a5,a4,8000112c <allocproc+0x80>
}
    80001150:	8526                	mv	a0,s1
    80001152:	60e2                	ld	ra,24(sp)
    80001154:	6442                	ld	s0,16(sp)
    80001156:	64a2                	ld	s1,8(sp)
    80001158:	6902                	ld	s2,0(sp)
    8000115a:	6105                	addi	sp,sp,32
    8000115c:	8082                	ret
    freeproc(p);
    8000115e:	8526                	mv	a0,s1
    80001160:	efdff0ef          	jal	8000105c <freeproc>
    release(&p->lock);
    80001164:	8526                	mv	a0,s1
    80001166:	53d040ef          	jal	80005ea2 <release>
    return 0;
    8000116a:	84ca                	mv	s1,s2
    8000116c:	b7d5                	j	80001150 <allocproc+0xa4>
    freeproc(p);
    8000116e:	8526                	mv	a0,s1
    80001170:	eedff0ef          	jal	8000105c <freeproc>
    release(&p->lock);
    80001174:	8526                	mv	a0,s1
    80001176:	52d040ef          	jal	80005ea2 <release>
    return 0;
    8000117a:	84ca                	mv	s1,s2
    8000117c:	bfd1                	j	80001150 <allocproc+0xa4>

000000008000117e <userinit>:
{
    8000117e:	1101                	addi	sp,sp,-32
    80001180:	ec06                	sd	ra,24(sp)
    80001182:	e822                	sd	s0,16(sp)
    80001184:	e426                	sd	s1,8(sp)
    80001186:	1000                	addi	s0,sp,32
  p = allocproc();
    80001188:	f25ff0ef          	jal	800010ac <allocproc>
    8000118c:	84aa                	mv	s1,a0
  initproc = p;
    8000118e:	00009797          	auipc	a5,0x9
    80001192:	16a7b123          	sd	a0,354(a5) # 8000a2f0 <initproc>
  p->cwd = namei("/");
    80001196:	00006517          	auipc	a0,0x6
    8000119a:	f9a50513          	addi	a0,a0,-102 # 80007130 <etext+0x130>
    8000119e:	67f010ef          	jal	8000301c <namei>
    800011a2:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    800011a6:	478d                	li	a5,3
    800011a8:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    800011aa:	8526                	mv	a0,s1
    800011ac:	4f7040ef          	jal	80005ea2 <release>
}
    800011b0:	60e2                	ld	ra,24(sp)
    800011b2:	6442                	ld	s0,16(sp)
    800011b4:	64a2                	ld	s1,8(sp)
    800011b6:	6105                	addi	sp,sp,32
    800011b8:	8082                	ret

00000000800011ba <growproc>:
{
    800011ba:	1101                	addi	sp,sp,-32
    800011bc:	ec06                	sd	ra,24(sp)
    800011be:	e822                	sd	s0,16(sp)
    800011c0:	e426                	sd	s1,8(sp)
    800011c2:	e04a                	sd	s2,0(sp)
    800011c4:	1000                	addi	s0,sp,32
    800011c6:	892a                	mv	s2,a0
  struct proc *p = myproc();
    800011c8:	cc5ff0ef          	jal	80000e8c <myproc>
    800011cc:	84aa                	mv	s1,a0
  sz = p->sz;
    800011ce:	652c                	ld	a1,72(a0)
  if(n > 0){
    800011d0:	01204c63          	bgtz	s2,800011e8 <growproc+0x2e>
  } else if(n < 0){
    800011d4:	02094463          	bltz	s2,800011fc <growproc+0x42>
  p->sz = sz;
    800011d8:	e4ac                	sd	a1,72(s1)
  return 0;
    800011da:	4501                	li	a0,0
}
    800011dc:	60e2                	ld	ra,24(sp)
    800011de:	6442                	ld	s0,16(sp)
    800011e0:	64a2                	ld	s1,8(sp)
    800011e2:	6902                	ld	s2,0(sp)
    800011e4:	6105                	addi	sp,sp,32
    800011e6:	8082                	ret
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    800011e8:	4691                	li	a3,4
    800011ea:	00b90633          	add	a2,s2,a1
    800011ee:	6928                	ld	a0,80(a0)
    800011f0:	d44ff0ef          	jal	80000734 <uvmalloc>
    800011f4:	85aa                	mv	a1,a0
    800011f6:	f16d                	bnez	a0,800011d8 <growproc+0x1e>
      return -1;
    800011f8:	557d                	li	a0,-1
    800011fa:	b7cd                	j	800011dc <growproc+0x22>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    800011fc:	00b90633          	add	a2,s2,a1
    80001200:	6928                	ld	a0,80(a0)
    80001202:	ceeff0ef          	jal	800006f0 <uvmdealloc>
    80001206:	85aa                	mv	a1,a0
    80001208:	bfc1                	j	800011d8 <growproc+0x1e>

000000008000120a <kfork>:
{
    8000120a:	7139                	addi	sp,sp,-64
    8000120c:	fc06                	sd	ra,56(sp)
    8000120e:	f822                	sd	s0,48(sp)
    80001210:	f04a                	sd	s2,32(sp)
    80001212:	e852                	sd	s4,16(sp)
    80001214:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001216:	c77ff0ef          	jal	80000e8c <myproc>
    8000121a:	8a2a                	mv	s4,a0
  if((np = allocproc()) == 0){
    8000121c:	e91ff0ef          	jal	800010ac <allocproc>
    80001220:	14050263          	beqz	a0,80001364 <kfork+0x15a>
    80001224:	ec4e                	sd	s3,24(sp)
    80001226:	89aa                	mv	s3,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001228:	048a3603          	ld	a2,72(s4)
    8000122c:	692c                	ld	a1,80(a0)
    8000122e:	050a3503          	ld	a0,80(s4)
    80001232:	e3aff0ef          	jal	8000086c <uvmcopy>
    80001236:	04054a63          	bltz	a0,8000128a <kfork+0x80>
    8000123a:	f426                	sd	s1,40(sp)
    8000123c:	e456                	sd	s5,8(sp)
  np->sz = p->sz;
    8000123e:	048a3783          	ld	a5,72(s4)
    80001242:	04f9b423          	sd	a5,72(s3)
  *(np->trapframe) = *(p->trapframe);
    80001246:	058a3683          	ld	a3,88(s4)
    8000124a:	87b6                	mv	a5,a3
    8000124c:	0589b703          	ld	a4,88(s3)
    80001250:	12068693          	addi	a3,a3,288
    80001254:	0007b803          	ld	a6,0(a5)
    80001258:	6788                	ld	a0,8(a5)
    8000125a:	6b8c                	ld	a1,16(a5)
    8000125c:	6f90                	ld	a2,24(a5)
    8000125e:	01073023          	sd	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001262:	e708                	sd	a0,8(a4)
    80001264:	eb0c                	sd	a1,16(a4)
    80001266:	ef10                	sd	a2,24(a4)
    80001268:	02078793          	addi	a5,a5,32
    8000126c:	02070713          	addi	a4,a4,32
    80001270:	fed792e3          	bne	a5,a3,80001254 <kfork+0x4a>
  np->trapframe->a0 = 0;
    80001274:	0589b783          	ld	a5,88(s3)
    80001278:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    8000127c:	0d0a0493          	addi	s1,s4,208
    80001280:	0d098913          	addi	s2,s3,208
    80001284:	150a0a93          	addi	s5,s4,336
    80001288:	a831                	j	800012a4 <kfork+0x9a>
    freeproc(np);
    8000128a:	854e                	mv	a0,s3
    8000128c:	dd1ff0ef          	jal	8000105c <freeproc>
    release(&np->lock);
    80001290:	854e                	mv	a0,s3
    80001292:	411040ef          	jal	80005ea2 <release>
    return -1;
    80001296:	597d                	li	s2,-1
    80001298:	69e2                	ld	s3,24(sp)
    8000129a:	a875                	j	80001356 <kfork+0x14c>
  for(i = 0; i < NOFILE; i++)
    8000129c:	04a1                	addi	s1,s1,8
    8000129e:	0921                	addi	s2,s2,8
    800012a0:	01548963          	beq	s1,s5,800012b2 <kfork+0xa8>
    if(p->ofile[i])
    800012a4:	6088                	ld	a0,0(s1)
    800012a6:	d97d                	beqz	a0,8000129c <kfork+0x92>
      np->ofile[i] = filedup(p->ofile[i]);
    800012a8:	30e020ef          	jal	800035b6 <filedup>
    800012ac:	00a93023          	sd	a0,0(s2)
    800012b0:	b7f5                	j	8000129c <kfork+0x92>
  np->cwd = idup(p->cwd);
    800012b2:	150a3503          	ld	a0,336(s4)
    800012b6:	51a010ef          	jal	800027d0 <idup>
    800012ba:	14a9b823          	sd	a0,336(s3)
  for (i = 0; i < MAXVMA; i++) {
    800012be:	168a0913          	addi	s2,s4,360
    800012c2:	16898493          	addi	s1,s3,360
    800012c6:	3e898a93          	addi	s5,s3,1000
    800012ca:	a819                	j	800012e0 <kfork+0xd6>
      np->vmas[i].used = 0;
    800012cc:	0204a223          	sw	zero,36(s1)
      np->vmas[i].f = 0;
    800012d0:	0004bc23          	sd	zero,24(s1)
  for (i = 0; i < MAXVMA; i++) {
    800012d4:	02890913          	addi	s2,s2,40
    800012d8:	02848493          	addi	s1,s1,40
    800012dc:	03548963          	beq	s1,s5,8000130e <kfork+0x104>
    if (p->vmas[i].used) {
    800012e0:	02492783          	lw	a5,36(s2)
    800012e4:	d7e5                	beqz	a5,800012cc <kfork+0xc2>
      np->vmas[i] = p->vmas[i];
    800012e6:	00093603          	ld	a2,0(s2)
    800012ea:	00893683          	ld	a3,8(s2)
    800012ee:	01093703          	ld	a4,16(s2)
    800012f2:	01893503          	ld	a0,24(s2)
    800012f6:	02093783          	ld	a5,32(s2)
    800012fa:	e090                	sd	a2,0(s1)
    800012fc:	e494                	sd	a3,8(s1)
    800012fe:	e898                	sd	a4,16(s1)
    80001300:	ec88                	sd	a0,24(s1)
    80001302:	f09c                	sd	a5,32(s1)
      if (np->vmas[i].f)
    80001304:	d961                	beqz	a0,800012d4 <kfork+0xca>
        np->vmas[i].f = filedup(np->vmas[i].f);
    80001306:	2b0020ef          	jal	800035b6 <filedup>
    8000130a:	ec88                	sd	a0,24(s1)
    8000130c:	b7e1                	j	800012d4 <kfork+0xca>
  safestrcpy(np->name, p->name, sizeof(p->name));
    8000130e:	4641                	li	a2,16
    80001310:	158a0593          	addi	a1,s4,344
    80001314:	15898513          	addi	a0,s3,344
    80001318:	f75fe0ef          	jal	8000028c <safestrcpy>
  pid = np->pid;
    8000131c:	0309a903          	lw	s2,48(s3)
  release(&np->lock);
    80001320:	854e                	mv	a0,s3
    80001322:	381040ef          	jal	80005ea2 <release>
  acquire(&wait_lock);
    80001326:	00009497          	auipc	s1,0x9
    8000132a:	02248493          	addi	s1,s1,34 # 8000a348 <wait_lock>
    8000132e:	8526                	mv	a0,s1
    80001330:	2db040ef          	jal	80005e0a <acquire>
  np->parent = p;
    80001334:	0349bc23          	sd	s4,56(s3)
  release(&wait_lock);
    80001338:	8526                	mv	a0,s1
    8000133a:	369040ef          	jal	80005ea2 <release>
  acquire(&np->lock);
    8000133e:	854e                	mv	a0,s3
    80001340:	2cb040ef          	jal	80005e0a <acquire>
  np->state = RUNNABLE;
    80001344:	478d                	li	a5,3
    80001346:	00f9ac23          	sw	a5,24(s3)
  release(&np->lock);
    8000134a:	854e                	mv	a0,s3
    8000134c:	357040ef          	jal	80005ea2 <release>
  return pid;
    80001350:	74a2                	ld	s1,40(sp)
    80001352:	69e2                	ld	s3,24(sp)
    80001354:	6aa2                	ld	s5,8(sp)
}
    80001356:	854a                	mv	a0,s2
    80001358:	70e2                	ld	ra,56(sp)
    8000135a:	7442                	ld	s0,48(sp)
    8000135c:	7902                	ld	s2,32(sp)
    8000135e:	6a42                	ld	s4,16(sp)
    80001360:	6121                	addi	sp,sp,64
    80001362:	8082                	ret
    return -1;
    80001364:	597d                	li	s2,-1
    80001366:	bfc5                	j	80001356 <kfork+0x14c>

0000000080001368 <scheduler>:
{
    80001368:	715d                	addi	sp,sp,-80
    8000136a:	e486                	sd	ra,72(sp)
    8000136c:	e0a2                	sd	s0,64(sp)
    8000136e:	fc26                	sd	s1,56(sp)
    80001370:	f84a                	sd	s2,48(sp)
    80001372:	f44e                	sd	s3,40(sp)
    80001374:	f052                	sd	s4,32(sp)
    80001376:	ec56                	sd	s5,24(sp)
    80001378:	e85a                	sd	s6,16(sp)
    8000137a:	e45e                	sd	s7,8(sp)
    8000137c:	e062                	sd	s8,0(sp)
    8000137e:	0880                	addi	s0,sp,80
    80001380:	8792                	mv	a5,tp
  int id = r_tp();
    80001382:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001384:	00779b13          	slli	s6,a5,0x7
    80001388:	00009717          	auipc	a4,0x9
    8000138c:	fa870713          	addi	a4,a4,-88 # 8000a330 <pid_lock>
    80001390:	975a                	add	a4,a4,s6
    80001392:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001396:	00009717          	auipc	a4,0x9
    8000139a:	fd270713          	addi	a4,a4,-46 # 8000a368 <cpus+0x8>
    8000139e:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    800013a0:	4c11                	li	s8,4
        c->proc = p;
    800013a2:	079e                	slli	a5,a5,0x7
    800013a4:	00009a17          	auipc	s4,0x9
    800013a8:	f8ca0a13          	addi	s4,s4,-116 # 8000a330 <pid_lock>
    800013ac:	9a3e                	add	s4,s4,a5
        found = 1;
    800013ae:	4b85                	li	s7,1
    for(p = proc; p < &proc[NPROC]; p++) {
    800013b0:	00019997          	auipc	s3,0x19
    800013b4:	db098993          	addi	s3,s3,-592 # 8001a160 <tickslock>
    800013b8:	a83d                	j	800013f6 <scheduler+0x8e>
      release(&p->lock);
    800013ba:	8526                	mv	a0,s1
    800013bc:	2e7040ef          	jal	80005ea2 <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    800013c0:	3e848493          	addi	s1,s1,1000
    800013c4:	03348563          	beq	s1,s3,800013ee <scheduler+0x86>
      acquire(&p->lock);
    800013c8:	8526                	mv	a0,s1
    800013ca:	241040ef          	jal	80005e0a <acquire>
      if(p->state == RUNNABLE) {
    800013ce:	4c9c                	lw	a5,24(s1)
    800013d0:	ff2795e3          	bne	a5,s2,800013ba <scheduler+0x52>
        p->state = RUNNING;
    800013d4:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    800013d8:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    800013dc:	06048593          	addi	a1,s1,96
    800013e0:	855a                	mv	a0,s6
    800013e2:	5be000ef          	jal	800019a0 <swtch>
        c->proc = 0;
    800013e6:	020a3823          	sd	zero,48(s4)
        found = 1;
    800013ea:	8ade                	mv	s5,s7
    800013ec:	b7f9                	j	800013ba <scheduler+0x52>
    if(found == 0) {
    800013ee:	000a9463          	bnez	s5,800013f6 <scheduler+0x8e>
      asm volatile("wfi");
    800013f2:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800013f6:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800013fa:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800013fe:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001402:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001406:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001408:	10079073          	csrw	sstatus,a5
    int found = 0;
    8000140c:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    8000140e:	00009497          	auipc	s1,0x9
    80001412:	35248493          	addi	s1,s1,850 # 8000a760 <proc>
      if(p->state == RUNNABLE) {
    80001416:	490d                	li	s2,3
    80001418:	bf45                	j	800013c8 <scheduler+0x60>

000000008000141a <sched>:
{
    8000141a:	7179                	addi	sp,sp,-48
    8000141c:	f406                	sd	ra,40(sp)
    8000141e:	f022                	sd	s0,32(sp)
    80001420:	ec26                	sd	s1,24(sp)
    80001422:	e84a                	sd	s2,16(sp)
    80001424:	e44e                	sd	s3,8(sp)
    80001426:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001428:	a65ff0ef          	jal	80000e8c <myproc>
    8000142c:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    8000142e:	173040ef          	jal	80005da0 <holding>
    80001432:	c92d                	beqz	a0,800014a4 <sched+0x8a>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001434:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001436:	2781                	sext.w	a5,a5
    80001438:	079e                	slli	a5,a5,0x7
    8000143a:	00009717          	auipc	a4,0x9
    8000143e:	ef670713          	addi	a4,a4,-266 # 8000a330 <pid_lock>
    80001442:	97ba                	add	a5,a5,a4
    80001444:	0a87a703          	lw	a4,168(a5)
    80001448:	4785                	li	a5,1
    8000144a:	06f71363          	bne	a4,a5,800014b0 <sched+0x96>
  if(p->state == RUNNING)
    8000144e:	4c98                	lw	a4,24(s1)
    80001450:	4791                	li	a5,4
    80001452:	06f70563          	beq	a4,a5,800014bc <sched+0xa2>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001456:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000145a:	8b89                	andi	a5,a5,2
  if(intr_get())
    8000145c:	e7b5                	bnez	a5,800014c8 <sched+0xae>
  asm volatile("mv %0, tp" : "=r" (x) );
    8000145e:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80001460:	00009917          	auipc	s2,0x9
    80001464:	ed090913          	addi	s2,s2,-304 # 8000a330 <pid_lock>
    80001468:	2781                	sext.w	a5,a5
    8000146a:	079e                	slli	a5,a5,0x7
    8000146c:	97ca                	add	a5,a5,s2
    8000146e:	0ac7a983          	lw	s3,172(a5)
    80001472:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    80001474:	2781                	sext.w	a5,a5
    80001476:	079e                	slli	a5,a5,0x7
    80001478:	00009597          	auipc	a1,0x9
    8000147c:	ef058593          	addi	a1,a1,-272 # 8000a368 <cpus+0x8>
    80001480:	95be                	add	a1,a1,a5
    80001482:	06048513          	addi	a0,s1,96
    80001486:	51a000ef          	jal	800019a0 <swtch>
    8000148a:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    8000148c:	2781                	sext.w	a5,a5
    8000148e:	079e                	slli	a5,a5,0x7
    80001490:	993e                	add	s2,s2,a5
    80001492:	0b392623          	sw	s3,172(s2)
}
    80001496:	70a2                	ld	ra,40(sp)
    80001498:	7402                	ld	s0,32(sp)
    8000149a:	64e2                	ld	s1,24(sp)
    8000149c:	6942                	ld	s2,16(sp)
    8000149e:	69a2                	ld	s3,8(sp)
    800014a0:	6145                	addi	sp,sp,48
    800014a2:	8082                	ret
    panic("sched p->lock");
    800014a4:	00006517          	auipc	a0,0x6
    800014a8:	c9450513          	addi	a0,a0,-876 # 80007138 <etext+0x138>
    800014ac:	6a2040ef          	jal	80005b4e <panic>
    panic("sched locks");
    800014b0:	00006517          	auipc	a0,0x6
    800014b4:	c9850513          	addi	a0,a0,-872 # 80007148 <etext+0x148>
    800014b8:	696040ef          	jal	80005b4e <panic>
    panic("sched RUNNING");
    800014bc:	00006517          	auipc	a0,0x6
    800014c0:	c9c50513          	addi	a0,a0,-868 # 80007158 <etext+0x158>
    800014c4:	68a040ef          	jal	80005b4e <panic>
    panic("sched interruptible");
    800014c8:	00006517          	auipc	a0,0x6
    800014cc:	ca050513          	addi	a0,a0,-864 # 80007168 <etext+0x168>
    800014d0:	67e040ef          	jal	80005b4e <panic>

00000000800014d4 <yield>:
{
    800014d4:	1101                	addi	sp,sp,-32
    800014d6:	ec06                	sd	ra,24(sp)
    800014d8:	e822                	sd	s0,16(sp)
    800014da:	e426                	sd	s1,8(sp)
    800014dc:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800014de:	9afff0ef          	jal	80000e8c <myproc>
    800014e2:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800014e4:	127040ef          	jal	80005e0a <acquire>
  p->state = RUNNABLE;
    800014e8:	478d                	li	a5,3
    800014ea:	cc9c                	sw	a5,24(s1)
  sched();
    800014ec:	f2fff0ef          	jal	8000141a <sched>
  release(&p->lock);
    800014f0:	8526                	mv	a0,s1
    800014f2:	1b1040ef          	jal	80005ea2 <release>
}
    800014f6:	60e2                	ld	ra,24(sp)
    800014f8:	6442                	ld	s0,16(sp)
    800014fa:	64a2                	ld	s1,8(sp)
    800014fc:	6105                	addi	sp,sp,32
    800014fe:	8082                	ret

0000000080001500 <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    80001500:	7179                	addi	sp,sp,-48
    80001502:	f406                	sd	ra,40(sp)
    80001504:	f022                	sd	s0,32(sp)
    80001506:	ec26                	sd	s1,24(sp)
    80001508:	e84a                	sd	s2,16(sp)
    8000150a:	e44e                	sd	s3,8(sp)
    8000150c:	1800                	addi	s0,sp,48
    8000150e:	89aa                	mv	s3,a0
    80001510:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001512:	97bff0ef          	jal	80000e8c <myproc>
    80001516:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    80001518:	0f3040ef          	jal	80005e0a <acquire>
  release(lk);
    8000151c:	854a                	mv	a0,s2
    8000151e:	185040ef          	jal	80005ea2 <release>

  // Go to sleep.
  p->chan = chan;
    80001522:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    80001526:	4789                	li	a5,2
    80001528:	cc9c                	sw	a5,24(s1)

  sched();
    8000152a:	ef1ff0ef          	jal	8000141a <sched>

  // Tidy up.
  p->chan = 0;
    8000152e:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    80001532:	8526                	mv	a0,s1
    80001534:	16f040ef          	jal	80005ea2 <release>
  acquire(lk);
    80001538:	854a                	mv	a0,s2
    8000153a:	0d1040ef          	jal	80005e0a <acquire>
}
    8000153e:	70a2                	ld	ra,40(sp)
    80001540:	7402                	ld	s0,32(sp)
    80001542:	64e2                	ld	s1,24(sp)
    80001544:	6942                	ld	s2,16(sp)
    80001546:	69a2                	ld	s3,8(sp)
    80001548:	6145                	addi	sp,sp,48
    8000154a:	8082                	ret

000000008000154c <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    8000154c:	7139                	addi	sp,sp,-64
    8000154e:	fc06                	sd	ra,56(sp)
    80001550:	f822                	sd	s0,48(sp)
    80001552:	f426                	sd	s1,40(sp)
    80001554:	f04a                	sd	s2,32(sp)
    80001556:	ec4e                	sd	s3,24(sp)
    80001558:	e852                	sd	s4,16(sp)
    8000155a:	e456                	sd	s5,8(sp)
    8000155c:	0080                	addi	s0,sp,64
    8000155e:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    80001560:	00009497          	auipc	s1,0x9
    80001564:	20048493          	addi	s1,s1,512 # 8000a760 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80001568:	4989                	li	s3,2
        p->state = RUNNABLE;
    8000156a:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    8000156c:	00019917          	auipc	s2,0x19
    80001570:	bf490913          	addi	s2,s2,-1036 # 8001a160 <tickslock>
    80001574:	a801                	j	80001584 <wakeup+0x38>
      }
      release(&p->lock);
    80001576:	8526                	mv	a0,s1
    80001578:	12b040ef          	jal	80005ea2 <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    8000157c:	3e848493          	addi	s1,s1,1000
    80001580:	03248263          	beq	s1,s2,800015a4 <wakeup+0x58>
    if(p != myproc()){
    80001584:	909ff0ef          	jal	80000e8c <myproc>
    80001588:	fea48ae3          	beq	s1,a0,8000157c <wakeup+0x30>
      acquire(&p->lock);
    8000158c:	8526                	mv	a0,s1
    8000158e:	07d040ef          	jal	80005e0a <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    80001592:	4c9c                	lw	a5,24(s1)
    80001594:	ff3791e3          	bne	a5,s3,80001576 <wakeup+0x2a>
    80001598:	709c                	ld	a5,32(s1)
    8000159a:	fd479ee3          	bne	a5,s4,80001576 <wakeup+0x2a>
        p->state = RUNNABLE;
    8000159e:	0154ac23          	sw	s5,24(s1)
    800015a2:	bfd1                	j	80001576 <wakeup+0x2a>
    }
  }
}
    800015a4:	70e2                	ld	ra,56(sp)
    800015a6:	7442                	ld	s0,48(sp)
    800015a8:	74a2                	ld	s1,40(sp)
    800015aa:	7902                	ld	s2,32(sp)
    800015ac:	69e2                	ld	s3,24(sp)
    800015ae:	6a42                	ld	s4,16(sp)
    800015b0:	6aa2                	ld	s5,8(sp)
    800015b2:	6121                	addi	sp,sp,64
    800015b4:	8082                	ret

00000000800015b6 <reparent>:
{
    800015b6:	7179                	addi	sp,sp,-48
    800015b8:	f406                	sd	ra,40(sp)
    800015ba:	f022                	sd	s0,32(sp)
    800015bc:	ec26                	sd	s1,24(sp)
    800015be:	e84a                	sd	s2,16(sp)
    800015c0:	e44e                	sd	s3,8(sp)
    800015c2:	e052                	sd	s4,0(sp)
    800015c4:	1800                	addi	s0,sp,48
    800015c6:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800015c8:	00009497          	auipc	s1,0x9
    800015cc:	19848493          	addi	s1,s1,408 # 8000a760 <proc>
      pp->parent = initproc;
    800015d0:	00009a17          	auipc	s4,0x9
    800015d4:	d20a0a13          	addi	s4,s4,-736 # 8000a2f0 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800015d8:	00019997          	auipc	s3,0x19
    800015dc:	b8898993          	addi	s3,s3,-1144 # 8001a160 <tickslock>
    800015e0:	a029                	j	800015ea <reparent+0x34>
    800015e2:	3e848493          	addi	s1,s1,1000
    800015e6:	01348b63          	beq	s1,s3,800015fc <reparent+0x46>
    if(pp->parent == p){
    800015ea:	7c9c                	ld	a5,56(s1)
    800015ec:	ff279be3          	bne	a5,s2,800015e2 <reparent+0x2c>
      pp->parent = initproc;
    800015f0:	000a3503          	ld	a0,0(s4)
    800015f4:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800015f6:	f57ff0ef          	jal	8000154c <wakeup>
    800015fa:	b7e5                	j	800015e2 <reparent+0x2c>
}
    800015fc:	70a2                	ld	ra,40(sp)
    800015fe:	7402                	ld	s0,32(sp)
    80001600:	64e2                	ld	s1,24(sp)
    80001602:	6942                	ld	s2,16(sp)
    80001604:	69a2                	ld	s3,8(sp)
    80001606:	6a02                	ld	s4,0(sp)
    80001608:	6145                	addi	sp,sp,48
    8000160a:	8082                	ret

000000008000160c <kexit>:
{
    8000160c:	7179                	addi	sp,sp,-48
    8000160e:	f406                	sd	ra,40(sp)
    80001610:	f022                	sd	s0,32(sp)
    80001612:	e052                	sd	s4,0(sp)
    80001614:	1800                	addi	s0,sp,48
    80001616:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    80001618:	875ff0ef          	jal	80000e8c <myproc>
  if(p == initproc)
    8000161c:	00009797          	auipc	a5,0x9
    80001620:	cd47b783          	ld	a5,-812(a5) # 8000a2f0 <initproc>
    80001624:	00a78d63          	beq	a5,a0,8000163e <kexit+0x32>
    80001628:	ec26                	sd	s1,24(sp)
    8000162a:	e84a                	sd	s2,16(sp)
    8000162c:	e44e                	sd	s3,8(sp)
    8000162e:	89aa                	mv	s3,a0
  vma_cleanup(p);
    80001630:	6b5020ef          	jal	800044e4 <vma_cleanup>
  for(int fd = 0; fd < NOFILE; fd++){
    80001634:	0d098493          	addi	s1,s3,208
    80001638:	15098913          	addi	s2,s3,336
    8000163c:	a00d                	j	8000165e <kexit+0x52>
    8000163e:	ec26                	sd	s1,24(sp)
    80001640:	e84a                	sd	s2,16(sp)
    80001642:	e44e                	sd	s3,8(sp)
    panic("init exiting");
    80001644:	00006517          	auipc	a0,0x6
    80001648:	b3c50513          	addi	a0,a0,-1220 # 80007180 <etext+0x180>
    8000164c:	502040ef          	jal	80005b4e <panic>
      fileclose(f);
    80001650:	7ad010ef          	jal	800035fc <fileclose>
      p->ofile[fd] = 0;
    80001654:	0004b023          	sd	zero,0(s1)
  for(int fd = 0; fd < NOFILE; fd++){
    80001658:	04a1                	addi	s1,s1,8
    8000165a:	01248563          	beq	s1,s2,80001664 <kexit+0x58>
    if(p->ofile[fd]){
    8000165e:	6088                	ld	a0,0(s1)
    80001660:	f965                	bnez	a0,80001650 <kexit+0x44>
    80001662:	bfdd                	j	80001658 <kexit+0x4c>
  begin_op();
    80001664:	38d010ef          	jal	800031f0 <begin_op>
  iput(p->cwd);
    80001668:	1509b503          	ld	a0,336(s3)
    8000166c:	31c010ef          	jal	80002988 <iput>
  end_op();
    80001670:	3eb010ef          	jal	8000325a <end_op>
  p->cwd = 0;
    80001674:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80001678:	00009497          	auipc	s1,0x9
    8000167c:	cd048493          	addi	s1,s1,-816 # 8000a348 <wait_lock>
    80001680:	8526                	mv	a0,s1
    80001682:	788040ef          	jal	80005e0a <acquire>
  reparent(p);
    80001686:	854e                	mv	a0,s3
    80001688:	f2fff0ef          	jal	800015b6 <reparent>
  wakeup(p->parent);
    8000168c:	0389b503          	ld	a0,56(s3)
    80001690:	ebdff0ef          	jal	8000154c <wakeup>
  acquire(&p->lock);
    80001694:	854e                	mv	a0,s3
    80001696:	774040ef          	jal	80005e0a <acquire>
  p->xstate = status;
    8000169a:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    8000169e:	4795                	li	a5,5
    800016a0:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    800016a4:	8526                	mv	a0,s1
    800016a6:	7fc040ef          	jal	80005ea2 <release>
  sched();
    800016aa:	d71ff0ef          	jal	8000141a <sched>
  panic("zombie exit");
    800016ae:	00006517          	auipc	a0,0x6
    800016b2:	ae250513          	addi	a0,a0,-1310 # 80007190 <etext+0x190>
    800016b6:	498040ef          	jal	80005b4e <panic>

00000000800016ba <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    800016ba:	7179                	addi	sp,sp,-48
    800016bc:	f406                	sd	ra,40(sp)
    800016be:	f022                	sd	s0,32(sp)
    800016c0:	ec26                	sd	s1,24(sp)
    800016c2:	e84a                	sd	s2,16(sp)
    800016c4:	e44e                	sd	s3,8(sp)
    800016c6:	1800                	addi	s0,sp,48
    800016c8:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    800016ca:	00009497          	auipc	s1,0x9
    800016ce:	09648493          	addi	s1,s1,150 # 8000a760 <proc>
    800016d2:	00019997          	auipc	s3,0x19
    800016d6:	a8e98993          	addi	s3,s3,-1394 # 8001a160 <tickslock>
    acquire(&p->lock);
    800016da:	8526                	mv	a0,s1
    800016dc:	72e040ef          	jal	80005e0a <acquire>
    if(p->pid == pid){
    800016e0:	589c                	lw	a5,48(s1)
    800016e2:	01278b63          	beq	a5,s2,800016f8 <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800016e6:	8526                	mv	a0,s1
    800016e8:	7ba040ef          	jal	80005ea2 <release>
  for(p = proc; p < &proc[NPROC]; p++){
    800016ec:	3e848493          	addi	s1,s1,1000
    800016f0:	ff3495e3          	bne	s1,s3,800016da <kkill+0x20>
  }
  return -1;
    800016f4:	557d                	li	a0,-1
    800016f6:	a819                	j	8000170c <kkill+0x52>
      p->killed = 1;
    800016f8:	4785                	li	a5,1
    800016fa:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    800016fc:	4c98                	lw	a4,24(s1)
    800016fe:	4789                	li	a5,2
    80001700:	00f70d63          	beq	a4,a5,8000171a <kkill+0x60>
      release(&p->lock);
    80001704:	8526                	mv	a0,s1
    80001706:	79c040ef          	jal	80005ea2 <release>
      return 0;
    8000170a:	4501                	li	a0,0
}
    8000170c:	70a2                	ld	ra,40(sp)
    8000170e:	7402                	ld	s0,32(sp)
    80001710:	64e2                	ld	s1,24(sp)
    80001712:	6942                	ld	s2,16(sp)
    80001714:	69a2                	ld	s3,8(sp)
    80001716:	6145                	addi	sp,sp,48
    80001718:	8082                	ret
        p->state = RUNNABLE;
    8000171a:	478d                	li	a5,3
    8000171c:	cc9c                	sw	a5,24(s1)
    8000171e:	b7dd                	j	80001704 <kkill+0x4a>

0000000080001720 <setkilled>:

void
setkilled(struct proc *p)
{
    80001720:	1101                	addi	sp,sp,-32
    80001722:	ec06                	sd	ra,24(sp)
    80001724:	e822                	sd	s0,16(sp)
    80001726:	e426                	sd	s1,8(sp)
    80001728:	1000                	addi	s0,sp,32
    8000172a:	84aa                	mv	s1,a0
  acquire(&p->lock);
    8000172c:	6de040ef          	jal	80005e0a <acquire>
  p->killed = 1;
    80001730:	4785                	li	a5,1
    80001732:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    80001734:	8526                	mv	a0,s1
    80001736:	76c040ef          	jal	80005ea2 <release>
}
    8000173a:	60e2                	ld	ra,24(sp)
    8000173c:	6442                	ld	s0,16(sp)
    8000173e:	64a2                	ld	s1,8(sp)
    80001740:	6105                	addi	sp,sp,32
    80001742:	8082                	ret

0000000080001744 <killed>:

int
killed(struct proc *p)
{
    80001744:	1101                	addi	sp,sp,-32
    80001746:	ec06                	sd	ra,24(sp)
    80001748:	e822                	sd	s0,16(sp)
    8000174a:	e426                	sd	s1,8(sp)
    8000174c:	e04a                	sd	s2,0(sp)
    8000174e:	1000                	addi	s0,sp,32
    80001750:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80001752:	6b8040ef          	jal	80005e0a <acquire>
  k = p->killed;
    80001756:	0284a903          	lw	s2,40(s1)
  release(&p->lock);
    8000175a:	8526                	mv	a0,s1
    8000175c:	746040ef          	jal	80005ea2 <release>
  return k;
}
    80001760:	854a                	mv	a0,s2
    80001762:	60e2                	ld	ra,24(sp)
    80001764:	6442                	ld	s0,16(sp)
    80001766:	64a2                	ld	s1,8(sp)
    80001768:	6902                	ld	s2,0(sp)
    8000176a:	6105                	addi	sp,sp,32
    8000176c:	8082                	ret

000000008000176e <kwait>:
{
    8000176e:	715d                	addi	sp,sp,-80
    80001770:	e486                	sd	ra,72(sp)
    80001772:	e0a2                	sd	s0,64(sp)
    80001774:	fc26                	sd	s1,56(sp)
    80001776:	f84a                	sd	s2,48(sp)
    80001778:	f44e                	sd	s3,40(sp)
    8000177a:	f052                	sd	s4,32(sp)
    8000177c:	ec56                	sd	s5,24(sp)
    8000177e:	e85a                	sd	s6,16(sp)
    80001780:	e45e                	sd	s7,8(sp)
    80001782:	e062                	sd	s8,0(sp)
    80001784:	0880                	addi	s0,sp,80
    80001786:	8b2a                	mv	s6,a0
  struct proc *p = myproc();
    80001788:	f04ff0ef          	jal	80000e8c <myproc>
    8000178c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000178e:	00009517          	auipc	a0,0x9
    80001792:	bba50513          	addi	a0,a0,-1094 # 8000a348 <wait_lock>
    80001796:	674040ef          	jal	80005e0a <acquire>
    havekids = 0;
    8000179a:	4b81                	li	s7,0
        if(pp->state == ZOMBIE){
    8000179c:	4a15                	li	s4,5
        havekids = 1;
    8000179e:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800017a0:	00019997          	auipc	s3,0x19
    800017a4:	9c098993          	addi	s3,s3,-1600 # 8001a160 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    800017a8:	00009c17          	auipc	s8,0x9
    800017ac:	ba0c0c13          	addi	s8,s8,-1120 # 8000a348 <wait_lock>
    800017b0:	a871                	j	8000184c <kwait+0xde>
          pid = pp->pid;
    800017b2:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    800017b6:	000b0c63          	beqz	s6,800017ce <kwait+0x60>
    800017ba:	4691                	li	a3,4
    800017bc:	02c48613          	addi	a2,s1,44
    800017c0:	85da                	mv	a1,s6
    800017c2:	05093503          	ld	a0,80(s2)
    800017c6:	be2ff0ef          	jal	80000ba8 <copyout>
    800017ca:	02054b63          	bltz	a0,80001800 <kwait+0x92>
          freeproc(pp);
    800017ce:	8526                	mv	a0,s1
    800017d0:	88dff0ef          	jal	8000105c <freeproc>
          release(&pp->lock);
    800017d4:	8526                	mv	a0,s1
    800017d6:	6cc040ef          	jal	80005ea2 <release>
          release(&wait_lock);
    800017da:	00009517          	auipc	a0,0x9
    800017de:	b6e50513          	addi	a0,a0,-1170 # 8000a348 <wait_lock>
    800017e2:	6c0040ef          	jal	80005ea2 <release>
}
    800017e6:	854e                	mv	a0,s3
    800017e8:	60a6                	ld	ra,72(sp)
    800017ea:	6406                	ld	s0,64(sp)
    800017ec:	74e2                	ld	s1,56(sp)
    800017ee:	7942                	ld	s2,48(sp)
    800017f0:	79a2                	ld	s3,40(sp)
    800017f2:	7a02                	ld	s4,32(sp)
    800017f4:	6ae2                	ld	s5,24(sp)
    800017f6:	6b42                	ld	s6,16(sp)
    800017f8:	6ba2                	ld	s7,8(sp)
    800017fa:	6c02                	ld	s8,0(sp)
    800017fc:	6161                	addi	sp,sp,80
    800017fe:	8082                	ret
            release(&pp->lock);
    80001800:	8526                	mv	a0,s1
    80001802:	6a0040ef          	jal	80005ea2 <release>
            release(&wait_lock);
    80001806:	00009517          	auipc	a0,0x9
    8000180a:	b4250513          	addi	a0,a0,-1214 # 8000a348 <wait_lock>
    8000180e:	694040ef          	jal	80005ea2 <release>
            return -1;
    80001812:	59fd                	li	s3,-1
    80001814:	bfc9                	j	800017e6 <kwait+0x78>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    80001816:	3e848493          	addi	s1,s1,1000
    8000181a:	03348063          	beq	s1,s3,8000183a <kwait+0xcc>
      if(pp->parent == p){
    8000181e:	7c9c                	ld	a5,56(s1)
    80001820:	ff279be3          	bne	a5,s2,80001816 <kwait+0xa8>
        acquire(&pp->lock);
    80001824:	8526                	mv	a0,s1
    80001826:	5e4040ef          	jal	80005e0a <acquire>
        if(pp->state == ZOMBIE){
    8000182a:	4c9c                	lw	a5,24(s1)
    8000182c:	f94783e3          	beq	a5,s4,800017b2 <kwait+0x44>
        release(&pp->lock);
    80001830:	8526                	mv	a0,s1
    80001832:	670040ef          	jal	80005ea2 <release>
        havekids = 1;
    80001836:	8756                	mv	a4,s5
    80001838:	bff9                	j	80001816 <kwait+0xa8>
    if(!havekids || killed(p)){
    8000183a:	cf19                	beqz	a4,80001858 <kwait+0xea>
    8000183c:	854a                	mv	a0,s2
    8000183e:	f07ff0ef          	jal	80001744 <killed>
    80001842:	e919                	bnez	a0,80001858 <kwait+0xea>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80001844:	85e2                	mv	a1,s8
    80001846:	854a                	mv	a0,s2
    80001848:	cb9ff0ef          	jal	80001500 <sleep>
    havekids = 0;
    8000184c:	875e                	mv	a4,s7
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000184e:	00009497          	auipc	s1,0x9
    80001852:	f1248493          	addi	s1,s1,-238 # 8000a760 <proc>
    80001856:	b7e1                	j	8000181e <kwait+0xb0>
      release(&wait_lock);
    80001858:	00009517          	auipc	a0,0x9
    8000185c:	af050513          	addi	a0,a0,-1296 # 8000a348 <wait_lock>
    80001860:	642040ef          	jal	80005ea2 <release>
      return -1;
    80001864:	59fd                	li	s3,-1
    80001866:	b741                	j	800017e6 <kwait+0x78>

0000000080001868 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80001868:	7179                	addi	sp,sp,-48
    8000186a:	f406                	sd	ra,40(sp)
    8000186c:	f022                	sd	s0,32(sp)
    8000186e:	ec26                	sd	s1,24(sp)
    80001870:	e84a                	sd	s2,16(sp)
    80001872:	e44e                	sd	s3,8(sp)
    80001874:	e052                	sd	s4,0(sp)
    80001876:	1800                	addi	s0,sp,48
    80001878:	84aa                	mv	s1,a0
    8000187a:	892e                	mv	s2,a1
    8000187c:	89b2                	mv	s3,a2
    8000187e:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    80001880:	e0cff0ef          	jal	80000e8c <myproc>
  if(user_dst){
    80001884:	cc99                	beqz	s1,800018a2 <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80001886:	86d2                	mv	a3,s4
    80001888:	864e                	mv	a2,s3
    8000188a:	85ca                	mv	a1,s2
    8000188c:	6928                	ld	a0,80(a0)
    8000188e:	b1aff0ef          	jal	80000ba8 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    80001892:	70a2                	ld	ra,40(sp)
    80001894:	7402                	ld	s0,32(sp)
    80001896:	64e2                	ld	s1,24(sp)
    80001898:	6942                	ld	s2,16(sp)
    8000189a:	69a2                	ld	s3,8(sp)
    8000189c:	6a02                	ld	s4,0(sp)
    8000189e:	6145                	addi	sp,sp,48
    800018a0:	8082                	ret
    memmove((char *)dst, src, len);
    800018a2:	000a061b          	sext.w	a2,s4
    800018a6:	85ce                	mv	a1,s3
    800018a8:	854a                	mv	a0,s2
    800018aa:	901fe0ef          	jal	800001aa <memmove>
    return 0;
    800018ae:	8526                	mv	a0,s1
    800018b0:	b7cd                	j	80001892 <either_copyout+0x2a>

00000000800018b2 <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    800018b2:	7179                	addi	sp,sp,-48
    800018b4:	f406                	sd	ra,40(sp)
    800018b6:	f022                	sd	s0,32(sp)
    800018b8:	ec26                	sd	s1,24(sp)
    800018ba:	e84a                	sd	s2,16(sp)
    800018bc:	e44e                	sd	s3,8(sp)
    800018be:	e052                	sd	s4,0(sp)
    800018c0:	1800                	addi	s0,sp,48
    800018c2:	892a                	mv	s2,a0
    800018c4:	84ae                	mv	s1,a1
    800018c6:	89b2                	mv	s3,a2
    800018c8:	8a36                	mv	s4,a3
  struct proc *p = myproc();
    800018ca:	dc2ff0ef          	jal	80000e8c <myproc>
  if(user_src){
    800018ce:	cc99                	beqz	s1,800018ec <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    800018d0:	86d2                	mv	a3,s4
    800018d2:	864e                	mv	a2,s3
    800018d4:	85ca                	mv	a1,s2
    800018d6:	6928                	ld	a0,80(a0)
    800018d8:	bb4ff0ef          	jal	80000c8c <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    800018dc:	70a2                	ld	ra,40(sp)
    800018de:	7402                	ld	s0,32(sp)
    800018e0:	64e2                	ld	s1,24(sp)
    800018e2:	6942                	ld	s2,16(sp)
    800018e4:	69a2                	ld	s3,8(sp)
    800018e6:	6a02                	ld	s4,0(sp)
    800018e8:	6145                	addi	sp,sp,48
    800018ea:	8082                	ret
    memmove(dst, (char*)src, len);
    800018ec:	000a061b          	sext.w	a2,s4
    800018f0:	85ce                	mv	a1,s3
    800018f2:	854a                	mv	a0,s2
    800018f4:	8b7fe0ef          	jal	800001aa <memmove>
    return 0;
    800018f8:	8526                	mv	a0,s1
    800018fa:	b7cd                	j	800018dc <either_copyin+0x2a>

00000000800018fc <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800018fc:	715d                	addi	sp,sp,-80
    800018fe:	e486                	sd	ra,72(sp)
    80001900:	e0a2                	sd	s0,64(sp)
    80001902:	fc26                	sd	s1,56(sp)
    80001904:	f84a                	sd	s2,48(sp)
    80001906:	f44e                	sd	s3,40(sp)
    80001908:	f052                	sd	s4,32(sp)
    8000190a:	ec56                	sd	s5,24(sp)
    8000190c:	e85a                	sd	s6,16(sp)
    8000190e:	e45e                	sd	s7,8(sp)
    80001910:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    80001912:	00005517          	auipc	a0,0x5
    80001916:	70650513          	addi	a0,a0,1798 # 80007018 <etext+0x18>
    8000191a:	74f030ef          	jal	80005868 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000191e:	00009497          	auipc	s1,0x9
    80001922:	f9a48493          	addi	s1,s1,-102 # 8000a8b8 <proc+0x158>
    80001926:	00019917          	auipc	s2,0x19
    8000192a:	99290913          	addi	s2,s2,-1646 # 8001a2b8 <bcache+0x140>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    8000192e:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    80001930:	00006997          	auipc	s3,0x6
    80001934:	87098993          	addi	s3,s3,-1936 # 800071a0 <etext+0x1a0>
    printf("%d %s %s", p->pid, state, p->name);
    80001938:	00006a97          	auipc	s5,0x6
    8000193c:	870a8a93          	addi	s5,s5,-1936 # 800071a8 <etext+0x1a8>
    printf("\n");
    80001940:	00005a17          	auipc	s4,0x5
    80001944:	6d8a0a13          	addi	s4,s4,1752 # 80007018 <etext+0x18>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001948:	00006b97          	auipc	s7,0x6
    8000194c:	dc8b8b93          	addi	s7,s7,-568 # 80007710 <states.0>
    80001950:	a829                	j	8000196a <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    80001952:	ed86a583          	lw	a1,-296(a3)
    80001956:	8556                	mv	a0,s5
    80001958:	711030ef          	jal	80005868 <printf>
    printf("\n");
    8000195c:	8552                	mv	a0,s4
    8000195e:	70b030ef          	jal	80005868 <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    80001962:	3e848493          	addi	s1,s1,1000
    80001966:	03248263          	beq	s1,s2,8000198a <procdump+0x8e>
    if(p->state == UNUSED)
    8000196a:	86a6                	mv	a3,s1
    8000196c:	ec04a783          	lw	a5,-320(s1)
    80001970:	dbed                	beqz	a5,80001962 <procdump+0x66>
      state = "???";
    80001972:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80001974:	fcfb6fe3          	bltu	s6,a5,80001952 <procdump+0x56>
    80001978:	02079713          	slli	a4,a5,0x20
    8000197c:	01d75793          	srli	a5,a4,0x1d
    80001980:	97de                	add	a5,a5,s7
    80001982:	6390                	ld	a2,0(a5)
    80001984:	f679                	bnez	a2,80001952 <procdump+0x56>
      state = "???";
    80001986:	864e                	mv	a2,s3
    80001988:	b7e9                	j	80001952 <procdump+0x56>
  }
}
    8000198a:	60a6                	ld	ra,72(sp)
    8000198c:	6406                	ld	s0,64(sp)
    8000198e:	74e2                	ld	s1,56(sp)
    80001990:	7942                	ld	s2,48(sp)
    80001992:	79a2                	ld	s3,40(sp)
    80001994:	7a02                	ld	s4,32(sp)
    80001996:	6ae2                	ld	s5,24(sp)
    80001998:	6b42                	ld	s6,16(sp)
    8000199a:	6ba2                	ld	s7,8(sp)
    8000199c:	6161                	addi	sp,sp,80
    8000199e:	8082                	ret

00000000800019a0 <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    800019a0:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    800019a4:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    800019a8:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    800019aa:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    800019ac:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    800019b0:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    800019b4:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    800019b8:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    800019bc:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    800019c0:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    800019c4:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    800019c8:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    800019cc:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    800019d0:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    800019d4:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    800019d8:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    800019dc:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    800019de:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    800019e0:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800019e4:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800019e8:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800019ec:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800019f0:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800019f4:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800019f8:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800019fc:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    80001a00:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    80001a04:	0685bd83          	ld	s11,104(a1)
        
        ret
    80001a08:	8082                	ret

0000000080001a0a <trapinit>:

extern int devintr();

void
trapinit(void)
{
    80001a0a:	1141                	addi	sp,sp,-16
    80001a0c:	e406                	sd	ra,8(sp)
    80001a0e:	e022                	sd	s0,0(sp)
    80001a10:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    80001a12:	00005597          	auipc	a1,0x5
    80001a16:	7d658593          	addi	a1,a1,2006 # 800071e8 <etext+0x1e8>
    80001a1a:	00018517          	auipc	a0,0x18
    80001a1e:	74650513          	addi	a0,a0,1862 # 8001a160 <tickslock>
    80001a22:	368040ef          	jal	80005d8a <initlock>
}
    80001a26:	60a2                	ld	ra,8(sp)
    80001a28:	6402                	ld	s0,0(sp)
    80001a2a:	0141                	addi	sp,sp,16
    80001a2c:	8082                	ret

0000000080001a2e <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    80001a2e:	1141                	addi	sp,sp,-16
    80001a30:	e422                	sd	s0,8(sp)
    80001a32:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001a34:	00003797          	auipc	a5,0x3
    80001a38:	33c78793          	addi	a5,a5,828 # 80004d70 <kernelvec>
    80001a3c:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    80001a40:	6422                	ld	s0,8(sp)
    80001a42:	0141                	addi	sp,sp,16
    80001a44:	8082                	ret

0000000080001a46 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80001a46:	1141                	addi	sp,sp,-16
    80001a48:	e406                	sd	ra,8(sp)
    80001a4a:	e022                	sd	s0,0(sp)
    80001a4c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    80001a4e:	c3eff0ef          	jal	80000e8c <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001a52:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001a56:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001a58:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    80001a5c:	04000737          	lui	a4,0x4000
    80001a60:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001a62:	0732                	slli	a4,a4,0xc
    80001a64:	00004797          	auipc	a5,0x4
    80001a68:	59c78793          	addi	a5,a5,1436 # 80006000 <_trampoline>
    80001a6c:	00004697          	auipc	a3,0x4
    80001a70:	59468693          	addi	a3,a3,1428 # 80006000 <_trampoline>
    80001a74:	8f95                	sub	a5,a5,a3
    80001a76:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001a78:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    80001a7c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    80001a7e:	18002773          	csrr	a4,satp
    80001a82:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80001a84:	6d38                	ld	a4,88(a0)
    80001a86:	613c                	ld	a5,64(a0)
    80001a88:	6685                	lui	a3,0x1
    80001a8a:	97b6                	add	a5,a5,a3
    80001a8c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    80001a8e:	6d3c                	ld	a5,88(a0)
    80001a90:	00000717          	auipc	a4,0x0
    80001a94:	0f870713          	addi	a4,a4,248 # 80001b88 <usertrap>
    80001a98:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    80001a9a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a9c:	8712                	mv	a4,tp
    80001a9e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001aa0:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80001aa4:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80001aa8:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001aac:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80001ab0:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001ab2:	6f9c                	ld	a5,24(a5)
    80001ab4:	14179073          	csrw	sepc,a5
}
    80001ab8:	60a2                	ld	ra,8(sp)
    80001aba:	6402                	ld	s0,0(sp)
    80001abc:	0141                	addi	sp,sp,16
    80001abe:	8082                	ret

0000000080001ac0 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80001ac0:	1101                	addi	sp,sp,-32
    80001ac2:	ec06                	sd	ra,24(sp)
    80001ac4:	e822                	sd	s0,16(sp)
    80001ac6:	1000                	addi	s0,sp,32
  if(cpuid() == 0){
    80001ac8:	b98ff0ef          	jal	80000e60 <cpuid>
    80001acc:	cd11                	beqz	a0,80001ae8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    80001ace:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80001ad2:	000f4737          	lui	a4,0xf4
    80001ad6:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80001ada:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80001adc:	14d79073          	csrw	stimecmp,a5
}
    80001ae0:	60e2                	ld	ra,24(sp)
    80001ae2:	6442                	ld	s0,16(sp)
    80001ae4:	6105                	addi	sp,sp,32
    80001ae6:	8082                	ret
    80001ae8:	e426                	sd	s1,8(sp)
    acquire(&tickslock);
    80001aea:	00018497          	auipc	s1,0x18
    80001aee:	67648493          	addi	s1,s1,1654 # 8001a160 <tickslock>
    80001af2:	8526                	mv	a0,s1
    80001af4:	316040ef          	jal	80005e0a <acquire>
    ticks++;
    80001af8:	00009517          	auipc	a0,0x9
    80001afc:	80050513          	addi	a0,a0,-2048 # 8000a2f8 <ticks>
    80001b00:	411c                	lw	a5,0(a0)
    80001b02:	2785                	addiw	a5,a5,1
    80001b04:	c11c                	sw	a5,0(a0)
    wakeup(&ticks);
    80001b06:	a47ff0ef          	jal	8000154c <wakeup>
    release(&tickslock);
    80001b0a:	8526                	mv	a0,s1
    80001b0c:	396040ef          	jal	80005ea2 <release>
    80001b10:	64a2                	ld	s1,8(sp)
    80001b12:	bf75                	j	80001ace <clockintr+0xe>

0000000080001b14 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    80001b14:	1101                	addi	sp,sp,-32
    80001b16:	ec06                	sd	ra,24(sp)
    80001b18:	e822                	sd	s0,16(sp)
    80001b1a:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001b1c:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    80001b20:	57fd                	li	a5,-1
    80001b22:	17fe                	slli	a5,a5,0x3f
    80001b24:	07a5                	addi	a5,a5,9
    80001b26:	00f70c63          	beq	a4,a5,80001b3e <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    80001b2a:	57fd                	li	a5,-1
    80001b2c:	17fe                	slli	a5,a5,0x3f
    80001b2e:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    80001b30:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    80001b32:	04f70763          	beq	a4,a5,80001b80 <devintr+0x6c>
  }
}
    80001b36:	60e2                	ld	ra,24(sp)
    80001b38:	6442                	ld	s0,16(sp)
    80001b3a:	6105                	addi	sp,sp,32
    80001b3c:	8082                	ret
    80001b3e:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80001b40:	2dc030ef          	jal	80004e1c <plic_claim>
    80001b44:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    80001b46:	47a9                	li	a5,10
    80001b48:	00f50963          	beq	a0,a5,80001b5a <devintr+0x46>
    } else if(irq == VIRTIO0_IRQ){
    80001b4c:	4785                	li	a5,1
    80001b4e:	00f50963          	beq	a0,a5,80001b60 <devintr+0x4c>
    return 1;
    80001b52:	4505                	li	a0,1
    } else if(irq){
    80001b54:	e889                	bnez	s1,80001b66 <devintr+0x52>
    80001b56:	64a2                	ld	s1,8(sp)
    80001b58:	bff9                	j	80001b36 <devintr+0x22>
      uartintr();
    80001b5a:	1c4040ef          	jal	80005d1e <uartintr>
    if(irq)
    80001b5e:	a819                	j	80001b74 <devintr+0x60>
      virtio_disk_intr();
    80001b60:	782030ef          	jal	800052e2 <virtio_disk_intr>
    if(irq)
    80001b64:	a801                	j	80001b74 <devintr+0x60>
      printf("unexpected interrupt irq=%d\n", irq);
    80001b66:	85a6                	mv	a1,s1
    80001b68:	00005517          	auipc	a0,0x5
    80001b6c:	68850513          	addi	a0,a0,1672 # 800071f0 <etext+0x1f0>
    80001b70:	4f9030ef          	jal	80005868 <printf>
      plic_complete(irq);
    80001b74:	8526                	mv	a0,s1
    80001b76:	2c6030ef          	jal	80004e3c <plic_complete>
    return 1;
    80001b7a:	4505                	li	a0,1
    80001b7c:	64a2                	ld	s1,8(sp)
    80001b7e:	bf65                	j	80001b36 <devintr+0x22>
    clockintr();
    80001b80:	f41ff0ef          	jal	80001ac0 <clockintr>
    return 2;
    80001b84:	4509                	li	a0,2
    80001b86:	bf45                	j	80001b36 <devintr+0x22>

0000000080001b88 <usertrap>:
{
    80001b88:	1101                	addi	sp,sp,-32
    80001b8a:	ec06                	sd	ra,24(sp)
    80001b8c:	e822                	sd	s0,16(sp)
    80001b8e:	e426                	sd	s1,8(sp)
    80001b90:	e04a                	sd	s2,0(sp)
    80001b92:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001b94:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    80001b98:	1007f793          	andi	a5,a5,256
    80001b9c:	eba5                	bnez	a5,80001c0c <usertrap+0x84>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80001b9e:	00003797          	auipc	a5,0x3
    80001ba2:	1d278793          	addi	a5,a5,466 # 80004d70 <kernelvec>
    80001ba6:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    80001baa:	ae2ff0ef          	jal	80000e8c <myproc>
    80001bae:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80001bb0:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001bb2:	14102773          	csrr	a4,sepc
    80001bb6:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001bb8:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80001bbc:	47a1                	li	a5,8
    80001bbe:	04f70d63          	beq	a4,a5,80001c18 <usertrap+0x90>
  } else if((which_dev = devintr()) != 0){
    80001bc2:	f53ff0ef          	jal	80001b14 <devintr>
    80001bc6:	892a                	mv	s2,a0
    80001bc8:	e945                	bnez	a0,80001c78 <usertrap+0xf0>
    80001bca:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80001bce:	47bd                	li	a5,15
    80001bd0:	08f70863          	beq	a4,a5,80001c60 <usertrap+0xd8>
    80001bd4:	14202773          	csrr	a4,scause
    80001bd8:	47b5                	li	a5,13
    80001bda:	08f70363          	beq	a4,a5,80001c60 <usertrap+0xd8>
    80001bde:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    80001be2:	5890                	lw	a2,48(s1)
    80001be4:	00005517          	auipc	a0,0x5
    80001be8:	64c50513          	addi	a0,a0,1612 # 80007230 <etext+0x230>
    80001bec:	47d030ef          	jal	80005868 <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001bf0:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001bf4:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    80001bf8:	00005517          	auipc	a0,0x5
    80001bfc:	66850513          	addi	a0,a0,1640 # 80007260 <etext+0x260>
    80001c00:	469030ef          	jal	80005868 <printf>
    setkilled(p);
    80001c04:	8526                	mv	a0,s1
    80001c06:	b1bff0ef          	jal	80001720 <setkilled>
    80001c0a:	a035                	j	80001c36 <usertrap+0xae>
    panic("usertrap: not from user mode");
    80001c0c:	00005517          	auipc	a0,0x5
    80001c10:	60450513          	addi	a0,a0,1540 # 80007210 <etext+0x210>
    80001c14:	73b030ef          	jal	80005b4e <panic>
    if(killed(p))
    80001c18:	b2dff0ef          	jal	80001744 <killed>
    80001c1c:	ed15                	bnez	a0,80001c58 <usertrap+0xd0>
    p->trapframe->epc += 4;
    80001c1e:	6cb8                	ld	a4,88(s1)
    80001c20:	6f1c                	ld	a5,24(a4)
    80001c22:	0791                	addi	a5,a5,4
    80001c24:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001c26:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001c2a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001c2e:	10079073          	csrw	sstatus,a5
    syscall();
    80001c32:	246000ef          	jal	80001e78 <syscall>
  if(killed(p))
    80001c36:	8526                	mv	a0,s1
    80001c38:	b0dff0ef          	jal	80001744 <killed>
    80001c3c:	e139                	bnez	a0,80001c82 <usertrap+0xfa>
  prepare_return();
    80001c3e:	e09ff0ef          	jal	80001a46 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001c42:	68a8                	ld	a0,80(s1)
    80001c44:	8131                	srli	a0,a0,0xc
    80001c46:	57fd                	li	a5,-1
    80001c48:	17fe                	slli	a5,a5,0x3f
    80001c4a:	8d5d                	or	a0,a0,a5
}
    80001c4c:	60e2                	ld	ra,24(sp)
    80001c4e:	6442                	ld	s0,16(sp)
    80001c50:	64a2                	ld	s1,8(sp)
    80001c52:	6902                	ld	s2,0(sp)
    80001c54:	6105                	addi	sp,sp,32
    80001c56:	8082                	ret
      kexit(-1);
    80001c58:	557d                	li	a0,-1
    80001c5a:	9b3ff0ef          	jal	8000160c <kexit>
    80001c5e:	b7c1                	j	80001c1e <usertrap+0x96>
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001c60:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001c64:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    80001c68:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    80001c6a:	00163613          	seqz	a2,a2
    80001c6e:	68a8                	ld	a0,80(s1)
    80001c70:	d9dfe0ef          	jal	80000a0c <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13) &&
    80001c74:	f169                	bnez	a0,80001c36 <usertrap+0xae>
    80001c76:	b7a5                	j	80001bde <usertrap+0x56>
  if(killed(p))
    80001c78:	8526                	mv	a0,s1
    80001c7a:	acbff0ef          	jal	80001744 <killed>
    80001c7e:	c511                	beqz	a0,80001c8a <usertrap+0x102>
    80001c80:	a011                	j	80001c84 <usertrap+0xfc>
    80001c82:	4901                	li	s2,0
    kexit(-1);
    80001c84:	557d                	li	a0,-1
    80001c86:	987ff0ef          	jal	8000160c <kexit>
  if(which_dev == 2)
    80001c8a:	4789                	li	a5,2
    80001c8c:	faf919e3          	bne	s2,a5,80001c3e <usertrap+0xb6>
    yield();
    80001c90:	845ff0ef          	jal	800014d4 <yield>
    80001c94:	b76d                	j	80001c3e <usertrap+0xb6>

0000000080001c96 <kerneltrap>:
{
    80001c96:	7179                	addi	sp,sp,-48
    80001c98:	f406                	sd	ra,40(sp)
    80001c9a:	f022                	sd	s0,32(sp)
    80001c9c:	ec26                	sd	s1,24(sp)
    80001c9e:	e84a                	sd	s2,16(sp)
    80001ca0:	e44e                	sd	s3,8(sp)
    80001ca2:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001ca4:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001ca8:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    80001cac:	142029f3          	csrr	s3,scause
  if((sstatus & SSTATUS_SPP) == 0)
    80001cb0:	1004f793          	andi	a5,s1,256
    80001cb4:	c795                	beqz	a5,80001ce0 <kerneltrap+0x4a>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001cb6:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80001cba:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    80001cbc:	eb85                	bnez	a5,80001cec <kerneltrap+0x56>
  if((which_dev = devintr()) == 0){
    80001cbe:	e57ff0ef          	jal	80001b14 <devintr>
    80001cc2:	c91d                	beqz	a0,80001cf8 <kerneltrap+0x62>
  if(which_dev == 2 && myproc() != 0)
    80001cc4:	4789                	li	a5,2
    80001cc6:	04f50a63          	beq	a0,a5,80001d1a <kerneltrap+0x84>
  asm volatile("csrw sepc, %0" : : "r" (x));
    80001cca:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001cce:	10049073          	csrw	sstatus,s1
}
    80001cd2:	70a2                	ld	ra,40(sp)
    80001cd4:	7402                	ld	s0,32(sp)
    80001cd6:	64e2                	ld	s1,24(sp)
    80001cd8:	6942                	ld	s2,16(sp)
    80001cda:	69a2                	ld	s3,8(sp)
    80001cdc:	6145                	addi	sp,sp,48
    80001cde:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    80001ce0:	00005517          	auipc	a0,0x5
    80001ce4:	5a850513          	addi	a0,a0,1448 # 80007288 <etext+0x288>
    80001ce8:	667030ef          	jal	80005b4e <panic>
    panic("kerneltrap: interrupts enabled");
    80001cec:	00005517          	auipc	a0,0x5
    80001cf0:	5c450513          	addi	a0,a0,1476 # 800072b0 <etext+0x2b0>
    80001cf4:	65b030ef          	jal	80005b4e <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80001cf8:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    80001cfc:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    80001d00:	85ce                	mv	a1,s3
    80001d02:	00005517          	auipc	a0,0x5
    80001d06:	5ce50513          	addi	a0,a0,1486 # 800072d0 <etext+0x2d0>
    80001d0a:	35f030ef          	jal	80005868 <printf>
    panic("kerneltrap");
    80001d0e:	00005517          	auipc	a0,0x5
    80001d12:	5ea50513          	addi	a0,a0,1514 # 800072f8 <etext+0x2f8>
    80001d16:	639030ef          	jal	80005b4e <panic>
  if(which_dev == 2 && myproc() != 0)
    80001d1a:	972ff0ef          	jal	80000e8c <myproc>
    80001d1e:	d555                	beqz	a0,80001cca <kerneltrap+0x34>
    yield();
    80001d20:	fb4ff0ef          	jal	800014d4 <yield>
    80001d24:	b75d                	j	80001cca <kerneltrap+0x34>

0000000080001d26 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    80001d26:	1101                	addi	sp,sp,-32
    80001d28:	ec06                	sd	ra,24(sp)
    80001d2a:	e822                	sd	s0,16(sp)
    80001d2c:	e426                	sd	s1,8(sp)
    80001d2e:	1000                	addi	s0,sp,32
    80001d30:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001d32:	95aff0ef          	jal	80000e8c <myproc>
  switch (n) {
    80001d36:	4795                	li	a5,5
    80001d38:	0497e163          	bltu	a5,s1,80001d7a <argraw+0x54>
    80001d3c:	048a                	slli	s1,s1,0x2
    80001d3e:	00006717          	auipc	a4,0x6
    80001d42:	a0270713          	addi	a4,a4,-1534 # 80007740 <states.0+0x30>
    80001d46:	94ba                	add	s1,s1,a4
    80001d48:	409c                	lw	a5,0(s1)
    80001d4a:	97ba                	add	a5,a5,a4
    80001d4c:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    80001d4e:	6d3c                	ld	a5,88(a0)
    80001d50:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80001d52:	60e2                	ld	ra,24(sp)
    80001d54:	6442                	ld	s0,16(sp)
    80001d56:	64a2                	ld	s1,8(sp)
    80001d58:	6105                	addi	sp,sp,32
    80001d5a:	8082                	ret
    return p->trapframe->a1;
    80001d5c:	6d3c                	ld	a5,88(a0)
    80001d5e:	7fa8                	ld	a0,120(a5)
    80001d60:	bfcd                	j	80001d52 <argraw+0x2c>
    return p->trapframe->a2;
    80001d62:	6d3c                	ld	a5,88(a0)
    80001d64:	63c8                	ld	a0,128(a5)
    80001d66:	b7f5                	j	80001d52 <argraw+0x2c>
    return p->trapframe->a3;
    80001d68:	6d3c                	ld	a5,88(a0)
    80001d6a:	67c8                	ld	a0,136(a5)
    80001d6c:	b7dd                	j	80001d52 <argraw+0x2c>
    return p->trapframe->a4;
    80001d6e:	6d3c                	ld	a5,88(a0)
    80001d70:	6bc8                	ld	a0,144(a5)
    80001d72:	b7c5                	j	80001d52 <argraw+0x2c>
    return p->trapframe->a5;
    80001d74:	6d3c                	ld	a5,88(a0)
    80001d76:	6fc8                	ld	a0,152(a5)
    80001d78:	bfe9                	j	80001d52 <argraw+0x2c>
  panic("argraw");
    80001d7a:	00005517          	auipc	a0,0x5
    80001d7e:	58e50513          	addi	a0,a0,1422 # 80007308 <etext+0x308>
    80001d82:	5cd030ef          	jal	80005b4e <panic>

0000000080001d86 <fetchaddr>:
{
    80001d86:	1101                	addi	sp,sp,-32
    80001d88:	ec06                	sd	ra,24(sp)
    80001d8a:	e822                	sd	s0,16(sp)
    80001d8c:	e426                	sd	s1,8(sp)
    80001d8e:	e04a                	sd	s2,0(sp)
    80001d90:	1000                	addi	s0,sp,32
    80001d92:	84aa                	mv	s1,a0
    80001d94:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80001d96:	8f6ff0ef          	jal	80000e8c <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    80001d9a:	653c                	ld	a5,72(a0)
    80001d9c:	02f4f663          	bgeu	s1,a5,80001dc8 <fetchaddr+0x42>
    80001da0:	00848713          	addi	a4,s1,8
    80001da4:	02e7e463          	bltu	a5,a4,80001dcc <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80001da8:	46a1                	li	a3,8
    80001daa:	8626                	mv	a2,s1
    80001dac:	85ca                	mv	a1,s2
    80001dae:	6928                	ld	a0,80(a0)
    80001db0:	eddfe0ef          	jal	80000c8c <copyin>
    80001db4:	00a03533          	snez	a0,a0
    80001db8:	40a00533          	neg	a0,a0
}
    80001dbc:	60e2                	ld	ra,24(sp)
    80001dbe:	6442                	ld	s0,16(sp)
    80001dc0:	64a2                	ld	s1,8(sp)
    80001dc2:	6902                	ld	s2,0(sp)
    80001dc4:	6105                	addi	sp,sp,32
    80001dc6:	8082                	ret
    return -1;
    80001dc8:	557d                	li	a0,-1
    80001dca:	bfcd                	j	80001dbc <fetchaddr+0x36>
    80001dcc:	557d                	li	a0,-1
    80001dce:	b7fd                	j	80001dbc <fetchaddr+0x36>

0000000080001dd0 <fetchstr>:
{
    80001dd0:	7179                	addi	sp,sp,-48
    80001dd2:	f406                	sd	ra,40(sp)
    80001dd4:	f022                	sd	s0,32(sp)
    80001dd6:	ec26                	sd	s1,24(sp)
    80001dd8:	e84a                	sd	s2,16(sp)
    80001dda:	e44e                	sd	s3,8(sp)
    80001ddc:	1800                	addi	s0,sp,48
    80001dde:	892a                	mv	s2,a0
    80001de0:	84ae                	mv	s1,a1
    80001de2:	89b2                	mv	s3,a2
  struct proc *p = myproc();
    80001de4:	8a8ff0ef          	jal	80000e8c <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    80001de8:	86ce                	mv	a3,s3
    80001dea:	864a                	mv	a2,s2
    80001dec:	85a6                	mv	a1,s1
    80001dee:	6928                	ld	a0,80(a0)
    80001df0:	b45fe0ef          	jal	80000934 <copyinstr>
    80001df4:	00054c63          	bltz	a0,80001e0c <fetchstr+0x3c>
  return strlen(buf);
    80001df8:	8526                	mv	a0,s1
    80001dfa:	cc4fe0ef          	jal	800002be <strlen>
}
    80001dfe:	70a2                	ld	ra,40(sp)
    80001e00:	7402                	ld	s0,32(sp)
    80001e02:	64e2                	ld	s1,24(sp)
    80001e04:	6942                	ld	s2,16(sp)
    80001e06:	69a2                	ld	s3,8(sp)
    80001e08:	6145                	addi	sp,sp,48
    80001e0a:	8082                	ret
    return -1;
    80001e0c:	557d                	li	a0,-1
    80001e0e:	bfc5                	j	80001dfe <fetchstr+0x2e>

0000000080001e10 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    80001e10:	1101                	addi	sp,sp,-32
    80001e12:	ec06                	sd	ra,24(sp)
    80001e14:	e822                	sd	s0,16(sp)
    80001e16:	e426                	sd	s1,8(sp)
    80001e18:	1000                	addi	s0,sp,32
    80001e1a:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001e1c:	f0bff0ef          	jal	80001d26 <argraw>
    80001e20:	c088                	sw	a0,0(s1)
}
    80001e22:	60e2                	ld	ra,24(sp)
    80001e24:	6442                	ld	s0,16(sp)
    80001e26:	64a2                	ld	s1,8(sp)
    80001e28:	6105                	addi	sp,sp,32
    80001e2a:	8082                	ret

0000000080001e2c <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    80001e2c:	1101                	addi	sp,sp,-32
    80001e2e:	ec06                	sd	ra,24(sp)
    80001e30:	e822                	sd	s0,16(sp)
    80001e32:	e426                	sd	s1,8(sp)
    80001e34:	1000                	addi	s0,sp,32
    80001e36:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80001e38:	eefff0ef          	jal	80001d26 <argraw>
    80001e3c:	e088                	sd	a0,0(s1)
}
    80001e3e:	60e2                	ld	ra,24(sp)
    80001e40:	6442                	ld	s0,16(sp)
    80001e42:	64a2                	ld	s1,8(sp)
    80001e44:	6105                	addi	sp,sp,32
    80001e46:	8082                	ret

0000000080001e48 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80001e48:	7179                	addi	sp,sp,-48
    80001e4a:	f406                	sd	ra,40(sp)
    80001e4c:	f022                	sd	s0,32(sp)
    80001e4e:	ec26                	sd	s1,24(sp)
    80001e50:	e84a                	sd	s2,16(sp)
    80001e52:	1800                	addi	s0,sp,48
    80001e54:	84ae                	mv	s1,a1
    80001e56:	8932                	mv	s2,a2
  uint64 addr;
  argaddr(n, &addr);
    80001e58:	fd840593          	addi	a1,s0,-40
    80001e5c:	fd1ff0ef          	jal	80001e2c <argaddr>
  return fetchstr(addr, buf, max);
    80001e60:	864a                	mv	a2,s2
    80001e62:	85a6                	mv	a1,s1
    80001e64:	fd843503          	ld	a0,-40(s0)
    80001e68:	f69ff0ef          	jal	80001dd0 <fetchstr>
}
    80001e6c:	70a2                	ld	ra,40(sp)
    80001e6e:	7402                	ld	s0,32(sp)
    80001e70:	64e2                	ld	s1,24(sp)
    80001e72:	6942                	ld	s2,16(sp)
    80001e74:	6145                	addi	sp,sp,48
    80001e76:	8082                	ret

0000000080001e78 <syscall>:
#endif
};

void
syscall(void)
{
    80001e78:	1101                	addi	sp,sp,-32
    80001e7a:	ec06                	sd	ra,24(sp)
    80001e7c:	e822                	sd	s0,16(sp)
    80001e7e:	e426                	sd	s1,8(sp)
    80001e80:	e04a                	sd	s2,0(sp)
    80001e82:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80001e84:	808ff0ef          	jal	80000e8c <myproc>
    80001e88:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80001e8a:	05853903          	ld	s2,88(a0)
    80001e8e:	0a893783          	ld	a5,168(s2)
    80001e92:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80001e96:	37fd                	addiw	a5,a5,-1
    80001e98:	4759                	li	a4,22
    80001e9a:	00f76f63          	bltu	a4,a5,80001eb8 <syscall+0x40>
    80001e9e:	00369713          	slli	a4,a3,0x3
    80001ea2:	00006797          	auipc	a5,0x6
    80001ea6:	8b678793          	addi	a5,a5,-1866 # 80007758 <syscalls>
    80001eaa:	97ba                	add	a5,a5,a4
    80001eac:	639c                	ld	a5,0(a5)
    80001eae:	c789                	beqz	a5,80001eb8 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80001eb0:	9782                	jalr	a5
    80001eb2:	06a93823          	sd	a0,112(s2)
    80001eb6:	a829                	j	80001ed0 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80001eb8:	15848613          	addi	a2,s1,344
    80001ebc:	588c                	lw	a1,48(s1)
    80001ebe:	00005517          	auipc	a0,0x5
    80001ec2:	45250513          	addi	a0,a0,1106 # 80007310 <etext+0x310>
    80001ec6:	1a3030ef          	jal	80005868 <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80001eca:	6cbc                	ld	a5,88(s1)
    80001ecc:	577d                	li	a4,-1
    80001ece:	fbb8                	sd	a4,112(a5)
  }
}
    80001ed0:	60e2                	ld	ra,24(sp)
    80001ed2:	6442                	ld	s0,16(sp)
    80001ed4:	64a2                	ld	s1,8(sp)
    80001ed6:	6902                	ld	s2,0(sp)
    80001ed8:	6105                	addi	sp,sp,32
    80001eda:	8082                	ret

0000000080001edc <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80001edc:	1101                	addi	sp,sp,-32
    80001ede:	ec06                	sd	ra,24(sp)
    80001ee0:	e822                	sd	s0,16(sp)
    80001ee2:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80001ee4:	fec40593          	addi	a1,s0,-20
    80001ee8:	4501                	li	a0,0
    80001eea:	f27ff0ef          	jal	80001e10 <argint>
  kexit(n);
    80001eee:	fec42503          	lw	a0,-20(s0)
    80001ef2:	f1aff0ef          	jal	8000160c <kexit>
  return 0;  // not reached
}
    80001ef6:	4501                	li	a0,0
    80001ef8:	60e2                	ld	ra,24(sp)
    80001efa:	6442                	ld	s0,16(sp)
    80001efc:	6105                	addi	sp,sp,32
    80001efe:	8082                	ret

0000000080001f00 <sys_getpid>:

uint64
sys_getpid(void)
{
    80001f00:	1141                	addi	sp,sp,-16
    80001f02:	e406                	sd	ra,8(sp)
    80001f04:	e022                	sd	s0,0(sp)
    80001f06:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80001f08:	f85fe0ef          	jal	80000e8c <myproc>
}
    80001f0c:	5908                	lw	a0,48(a0)
    80001f0e:	60a2                	ld	ra,8(sp)
    80001f10:	6402                	ld	s0,0(sp)
    80001f12:	0141                	addi	sp,sp,16
    80001f14:	8082                	ret

0000000080001f16 <sys_fork>:

uint64
sys_fork(void)
{
    80001f16:	1141                	addi	sp,sp,-16
    80001f18:	e406                	sd	ra,8(sp)
    80001f1a:	e022                	sd	s0,0(sp)
    80001f1c:	0800                	addi	s0,sp,16
  return kfork();
    80001f1e:	aecff0ef          	jal	8000120a <kfork>
}
    80001f22:	60a2                	ld	ra,8(sp)
    80001f24:	6402                	ld	s0,0(sp)
    80001f26:	0141                	addi	sp,sp,16
    80001f28:	8082                	ret

0000000080001f2a <sys_wait>:

uint64
sys_wait(void)
{
    80001f2a:	1101                	addi	sp,sp,-32
    80001f2c:	ec06                	sd	ra,24(sp)
    80001f2e:	e822                	sd	s0,16(sp)
    80001f30:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80001f32:	fe840593          	addi	a1,s0,-24
    80001f36:	4501                	li	a0,0
    80001f38:	ef5ff0ef          	jal	80001e2c <argaddr>
  return kwait(p);
    80001f3c:	fe843503          	ld	a0,-24(s0)
    80001f40:	82fff0ef          	jal	8000176e <kwait>
}
    80001f44:	60e2                	ld	ra,24(sp)
    80001f46:	6442                	ld	s0,16(sp)
    80001f48:	6105                	addi	sp,sp,32
    80001f4a:	8082                	ret

0000000080001f4c <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80001f4c:	7179                	addi	sp,sp,-48
    80001f4e:	f406                	sd	ra,40(sp)
    80001f50:	f022                	sd	s0,32(sp)
    80001f52:	ec26                	sd	s1,24(sp)
    80001f54:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80001f56:	fd840593          	addi	a1,s0,-40
    80001f5a:	4501                	li	a0,0
    80001f5c:	eb5ff0ef          	jal	80001e10 <argint>
  argint(1, &t);
    80001f60:	fdc40593          	addi	a1,s0,-36
    80001f64:	4505                	li	a0,1
    80001f66:	eabff0ef          	jal	80001e10 <argint>
  addr = myproc()->sz;
    80001f6a:	f23fe0ef          	jal	80000e8c <myproc>
    80001f6e:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    80001f70:	fdc42703          	lw	a4,-36(s0)
    80001f74:	4785                	li	a5,1
    80001f76:	02f70163          	beq	a4,a5,80001f98 <sys_sbrk+0x4c>
    80001f7a:	fd842783          	lw	a5,-40(s0)
    80001f7e:	0007cd63          	bltz	a5,80001f98 <sys_sbrk+0x4c>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80001f82:	97a6                	add	a5,a5,s1
    80001f84:	0297e863          	bltu	a5,s1,80001fb4 <sys_sbrk+0x68>
      return -1;
    myproc()->sz += n;
    80001f88:	f05fe0ef          	jal	80000e8c <myproc>
    80001f8c:	fd842703          	lw	a4,-40(s0)
    80001f90:	653c                	ld	a5,72(a0)
    80001f92:	97ba                	add	a5,a5,a4
    80001f94:	e53c                	sd	a5,72(a0)
    80001f96:	a039                	j	80001fa4 <sys_sbrk+0x58>
    if(growproc(n) < 0) {
    80001f98:	fd842503          	lw	a0,-40(s0)
    80001f9c:	a1eff0ef          	jal	800011ba <growproc>
    80001fa0:	00054863          	bltz	a0,80001fb0 <sys_sbrk+0x64>
  }
  return addr;
}
    80001fa4:	8526                	mv	a0,s1
    80001fa6:	70a2                	ld	ra,40(sp)
    80001fa8:	7402                	ld	s0,32(sp)
    80001faa:	64e2                	ld	s1,24(sp)
    80001fac:	6145                	addi	sp,sp,48
    80001fae:	8082                	ret
      return -1;
    80001fb0:	54fd                	li	s1,-1
    80001fb2:	bfcd                	j	80001fa4 <sys_sbrk+0x58>
      return -1;
    80001fb4:	54fd                	li	s1,-1
    80001fb6:	b7fd                	j	80001fa4 <sys_sbrk+0x58>

0000000080001fb8 <sys_pause>:

uint64
sys_pause(void)
{
    80001fb8:	7139                	addi	sp,sp,-64
    80001fba:	fc06                	sd	ra,56(sp)
    80001fbc:	f822                	sd	s0,48(sp)
    80001fbe:	f04a                	sd	s2,32(sp)
    80001fc0:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80001fc2:	fcc40593          	addi	a1,s0,-52
    80001fc6:	4501                	li	a0,0
    80001fc8:	e49ff0ef          	jal	80001e10 <argint>
  if(n < 0)
    80001fcc:	fcc42783          	lw	a5,-52(s0)
    80001fd0:	0607c763          	bltz	a5,8000203e <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80001fd4:	00018517          	auipc	a0,0x18
    80001fd8:	18c50513          	addi	a0,a0,396 # 8001a160 <tickslock>
    80001fdc:	62f030ef          	jal	80005e0a <acquire>
  ticks0 = ticks;
    80001fe0:	00008917          	auipc	s2,0x8
    80001fe4:	31892903          	lw	s2,792(s2) # 8000a2f8 <ticks>
  while(ticks - ticks0 < n){
    80001fe8:	fcc42783          	lw	a5,-52(s0)
    80001fec:	cf8d                	beqz	a5,80002026 <sys_pause+0x6e>
    80001fee:	f426                	sd	s1,40(sp)
    80001ff0:	ec4e                	sd	s3,24(sp)
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80001ff2:	00018997          	auipc	s3,0x18
    80001ff6:	16e98993          	addi	s3,s3,366 # 8001a160 <tickslock>
    80001ffa:	00008497          	auipc	s1,0x8
    80001ffe:	2fe48493          	addi	s1,s1,766 # 8000a2f8 <ticks>
    if(killed(myproc())){
    80002002:	e8bfe0ef          	jal	80000e8c <myproc>
    80002006:	f3eff0ef          	jal	80001744 <killed>
    8000200a:	ed0d                	bnez	a0,80002044 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    8000200c:	85ce                	mv	a1,s3
    8000200e:	8526                	mv	a0,s1
    80002010:	cf0ff0ef          	jal	80001500 <sleep>
  while(ticks - ticks0 < n){
    80002014:	409c                	lw	a5,0(s1)
    80002016:	412787bb          	subw	a5,a5,s2
    8000201a:	fcc42703          	lw	a4,-52(s0)
    8000201e:	fee7e2e3          	bltu	a5,a4,80002002 <sys_pause+0x4a>
    80002022:	74a2                	ld	s1,40(sp)
    80002024:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002026:	00018517          	auipc	a0,0x18
    8000202a:	13a50513          	addi	a0,a0,314 # 8001a160 <tickslock>
    8000202e:	675030ef          	jal	80005ea2 <release>
  return 0;
    80002032:	4501                	li	a0,0
}
    80002034:	70e2                	ld	ra,56(sp)
    80002036:	7442                	ld	s0,48(sp)
    80002038:	7902                	ld	s2,32(sp)
    8000203a:	6121                	addi	sp,sp,64
    8000203c:	8082                	ret
    n = 0;
    8000203e:	fc042623          	sw	zero,-52(s0)
    80002042:	bf49                	j	80001fd4 <sys_pause+0x1c>
      release(&tickslock);
    80002044:	00018517          	auipc	a0,0x18
    80002048:	11c50513          	addi	a0,a0,284 # 8001a160 <tickslock>
    8000204c:	657030ef          	jal	80005ea2 <release>
      return -1;
    80002050:	557d                	li	a0,-1
    80002052:	74a2                	ld	s1,40(sp)
    80002054:	69e2                	ld	s3,24(sp)
    80002056:	bff9                	j	80002034 <sys_pause+0x7c>

0000000080002058 <sys_kill>:

uint64
sys_kill(void)
{
    80002058:	1101                	addi	sp,sp,-32
    8000205a:	ec06                	sd	ra,24(sp)
    8000205c:	e822                	sd	s0,16(sp)
    8000205e:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002060:	fec40593          	addi	a1,s0,-20
    80002064:	4501                	li	a0,0
    80002066:	dabff0ef          	jal	80001e10 <argint>
  return kkill(pid);
    8000206a:	fec42503          	lw	a0,-20(s0)
    8000206e:	e4cff0ef          	jal	800016ba <kkill>
}
    80002072:	60e2                	ld	ra,24(sp)
    80002074:	6442                	ld	s0,16(sp)
    80002076:	6105                	addi	sp,sp,32
    80002078:	8082                	ret

000000008000207a <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    8000207a:	1101                	addi	sp,sp,-32
    8000207c:	ec06                	sd	ra,24(sp)
    8000207e:	e822                	sd	s0,16(sp)
    80002080:	e426                	sd	s1,8(sp)
    80002082:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002084:	00018517          	auipc	a0,0x18
    80002088:	0dc50513          	addi	a0,a0,220 # 8001a160 <tickslock>
    8000208c:	57f030ef          	jal	80005e0a <acquire>
  xticks = ticks;
    80002090:	00008497          	auipc	s1,0x8
    80002094:	2684a483          	lw	s1,616(s1) # 8000a2f8 <ticks>
  release(&tickslock);
    80002098:	00018517          	auipc	a0,0x18
    8000209c:	0c850513          	addi	a0,a0,200 # 8001a160 <tickslock>
    800020a0:	603030ef          	jal	80005ea2 <release>
  return xticks;
}
    800020a4:	02049513          	slli	a0,s1,0x20
    800020a8:	9101                	srli	a0,a0,0x20
    800020aa:	60e2                	ld	ra,24(sp)
    800020ac:	6442                	ld	s0,16(sp)
    800020ae:	64a2                	ld	s1,8(sp)
    800020b0:	6105                	addi	sp,sp,32
    800020b2:	8082                	ret

00000000800020b4 <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    800020b4:	7179                	addi	sp,sp,-48
    800020b6:	f406                	sd	ra,40(sp)
    800020b8:	f022                	sd	s0,32(sp)
    800020ba:	ec26                	sd	s1,24(sp)
    800020bc:	e84a                	sd	s2,16(sp)
    800020be:	e44e                	sd	s3,8(sp)
    800020c0:	e052                	sd	s4,0(sp)
    800020c2:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    800020c4:	00005597          	auipc	a1,0x5
    800020c8:	26c58593          	addi	a1,a1,620 # 80007330 <etext+0x330>
    800020cc:	00018517          	auipc	a0,0x18
    800020d0:	0ac50513          	addi	a0,a0,172 # 8001a178 <bcache>
    800020d4:	4b7030ef          	jal	80005d8a <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    800020d8:	00020797          	auipc	a5,0x20
    800020dc:	0a078793          	addi	a5,a5,160 # 80022178 <bcache+0x8000>
    800020e0:	00020717          	auipc	a4,0x20
    800020e4:	30070713          	addi	a4,a4,768 # 800223e0 <bcache+0x8268>
    800020e8:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    800020ec:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    800020f0:	00018497          	auipc	s1,0x18
    800020f4:	0a048493          	addi	s1,s1,160 # 8001a190 <bcache+0x18>
    b->next = bcache.head.next;
    800020f8:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    800020fa:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    800020fc:	00005a17          	auipc	s4,0x5
    80002100:	23ca0a13          	addi	s4,s4,572 # 80007338 <etext+0x338>
    b->next = bcache.head.next;
    80002104:	2b893783          	ld	a5,696(s2)
    80002108:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    8000210a:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    8000210e:	85d2                	mv	a1,s4
    80002110:	01048513          	addi	a0,s1,16
    80002114:	322010ef          	jal	80003436 <initsleeplock>
    bcache.head.next->prev = b;
    80002118:	2b893783          	ld	a5,696(s2)
    8000211c:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    8000211e:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002122:	45848493          	addi	s1,s1,1112
    80002126:	fd349fe3          	bne	s1,s3,80002104 <binit+0x50>
  }
}
    8000212a:	70a2                	ld	ra,40(sp)
    8000212c:	7402                	ld	s0,32(sp)
    8000212e:	64e2                	ld	s1,24(sp)
    80002130:	6942                	ld	s2,16(sp)
    80002132:	69a2                	ld	s3,8(sp)
    80002134:	6a02                	ld	s4,0(sp)
    80002136:	6145                	addi	sp,sp,48
    80002138:	8082                	ret

000000008000213a <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    8000213a:	7179                	addi	sp,sp,-48
    8000213c:	f406                	sd	ra,40(sp)
    8000213e:	f022                	sd	s0,32(sp)
    80002140:	ec26                	sd	s1,24(sp)
    80002142:	e84a                	sd	s2,16(sp)
    80002144:	e44e                	sd	s3,8(sp)
    80002146:	1800                	addi	s0,sp,48
    80002148:	892a                	mv	s2,a0
    8000214a:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    8000214c:	00018517          	auipc	a0,0x18
    80002150:	02c50513          	addi	a0,a0,44 # 8001a178 <bcache>
    80002154:	4b7030ef          	jal	80005e0a <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002158:	00020497          	auipc	s1,0x20
    8000215c:	2d84b483          	ld	s1,728(s1) # 80022430 <bcache+0x82b8>
    80002160:	00020797          	auipc	a5,0x20
    80002164:	28078793          	addi	a5,a5,640 # 800223e0 <bcache+0x8268>
    80002168:	02f48b63          	beq	s1,a5,8000219e <bread+0x64>
    8000216c:	873e                	mv	a4,a5
    8000216e:	a021                	j	80002176 <bread+0x3c>
    80002170:	68a4                	ld	s1,80(s1)
    80002172:	02e48663          	beq	s1,a4,8000219e <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002176:	449c                	lw	a5,8(s1)
    80002178:	ff279ce3          	bne	a5,s2,80002170 <bread+0x36>
    8000217c:	44dc                	lw	a5,12(s1)
    8000217e:	ff3799e3          	bne	a5,s3,80002170 <bread+0x36>
      b->refcnt++;
    80002182:	40bc                	lw	a5,64(s1)
    80002184:	2785                	addiw	a5,a5,1
    80002186:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002188:	00018517          	auipc	a0,0x18
    8000218c:	ff050513          	addi	a0,a0,-16 # 8001a178 <bcache>
    80002190:	513030ef          	jal	80005ea2 <release>
      acquiresleep(&b->lock);
    80002194:	01048513          	addi	a0,s1,16
    80002198:	2d4010ef          	jal	8000346c <acquiresleep>
      return b;
    8000219c:	a889                	j	800021ee <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    8000219e:	00020497          	auipc	s1,0x20
    800021a2:	28a4b483          	ld	s1,650(s1) # 80022428 <bcache+0x82b0>
    800021a6:	00020797          	auipc	a5,0x20
    800021aa:	23a78793          	addi	a5,a5,570 # 800223e0 <bcache+0x8268>
    800021ae:	00f48863          	beq	s1,a5,800021be <bread+0x84>
    800021b2:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    800021b4:	40bc                	lw	a5,64(s1)
    800021b6:	cb91                	beqz	a5,800021ca <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    800021b8:	64a4                	ld	s1,72(s1)
    800021ba:	fee49de3          	bne	s1,a4,800021b4 <bread+0x7a>
  panic("bget: no buffers");
    800021be:	00005517          	auipc	a0,0x5
    800021c2:	18250513          	addi	a0,a0,386 # 80007340 <etext+0x340>
    800021c6:	189030ef          	jal	80005b4e <panic>
      b->dev = dev;
    800021ca:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    800021ce:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    800021d2:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    800021d6:	4785                	li	a5,1
    800021d8:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    800021da:	00018517          	auipc	a0,0x18
    800021de:	f9e50513          	addi	a0,a0,-98 # 8001a178 <bcache>
    800021e2:	4c1030ef          	jal	80005ea2 <release>
      acquiresleep(&b->lock);
    800021e6:	01048513          	addi	a0,s1,16
    800021ea:	282010ef          	jal	8000346c <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    800021ee:	409c                	lw	a5,0(s1)
    800021f0:	cb89                	beqz	a5,80002202 <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    800021f2:	8526                	mv	a0,s1
    800021f4:	70a2                	ld	ra,40(sp)
    800021f6:	7402                	ld	s0,32(sp)
    800021f8:	64e2                	ld	s1,24(sp)
    800021fa:	6942                	ld	s2,16(sp)
    800021fc:	69a2                	ld	s3,8(sp)
    800021fe:	6145                	addi	sp,sp,48
    80002200:	8082                	ret
    virtio_disk_rw(b, 0);
    80002202:	4581                	li	a1,0
    80002204:	8526                	mv	a0,s1
    80002206:	6cb020ef          	jal	800050d0 <virtio_disk_rw>
    b->valid = 1;
    8000220a:	4785                	li	a5,1
    8000220c:	c09c                	sw	a5,0(s1)
  return b;
    8000220e:	b7d5                	j	800021f2 <bread+0xb8>

0000000080002210 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002210:	1101                	addi	sp,sp,-32
    80002212:	ec06                	sd	ra,24(sp)
    80002214:	e822                	sd	s0,16(sp)
    80002216:	e426                	sd	s1,8(sp)
    80002218:	1000                	addi	s0,sp,32
    8000221a:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    8000221c:	0541                	addi	a0,a0,16
    8000221e:	2cc010ef          	jal	800034ea <holdingsleep>
    80002222:	c911                	beqz	a0,80002236 <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002224:	4585                	li	a1,1
    80002226:	8526                	mv	a0,s1
    80002228:	6a9020ef          	jal	800050d0 <virtio_disk_rw>
}
    8000222c:	60e2                	ld	ra,24(sp)
    8000222e:	6442                	ld	s0,16(sp)
    80002230:	64a2                	ld	s1,8(sp)
    80002232:	6105                	addi	sp,sp,32
    80002234:	8082                	ret
    panic("bwrite");
    80002236:	00005517          	auipc	a0,0x5
    8000223a:	12250513          	addi	a0,a0,290 # 80007358 <etext+0x358>
    8000223e:	111030ef          	jal	80005b4e <panic>

0000000080002242 <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002242:	1101                	addi	sp,sp,-32
    80002244:	ec06                	sd	ra,24(sp)
    80002246:	e822                	sd	s0,16(sp)
    80002248:	e426                	sd	s1,8(sp)
    8000224a:	e04a                	sd	s2,0(sp)
    8000224c:	1000                	addi	s0,sp,32
    8000224e:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002250:	01050913          	addi	s2,a0,16
    80002254:	854a                	mv	a0,s2
    80002256:	294010ef          	jal	800034ea <holdingsleep>
    8000225a:	c135                	beqz	a0,800022be <brelse+0x7c>
    panic("brelse");

  releasesleep(&b->lock);
    8000225c:	854a                	mv	a0,s2
    8000225e:	254010ef          	jal	800034b2 <releasesleep>

  acquire(&bcache.lock);
    80002262:	00018517          	auipc	a0,0x18
    80002266:	f1650513          	addi	a0,a0,-234 # 8001a178 <bcache>
    8000226a:	3a1030ef          	jal	80005e0a <acquire>
  b->refcnt--;
    8000226e:	40bc                	lw	a5,64(s1)
    80002270:	37fd                	addiw	a5,a5,-1
    80002272:	0007871b          	sext.w	a4,a5
    80002276:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002278:	e71d                	bnez	a4,800022a6 <brelse+0x64>
    // no one is waiting for it.
    b->next->prev = b->prev;
    8000227a:	68b8                	ld	a4,80(s1)
    8000227c:	64bc                	ld	a5,72(s1)
    8000227e:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002280:	68b8                	ld	a4,80(s1)
    80002282:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002284:	00020797          	auipc	a5,0x20
    80002288:	ef478793          	addi	a5,a5,-268 # 80022178 <bcache+0x8000>
    8000228c:	2b87b703          	ld	a4,696(a5)
    80002290:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002292:	00020717          	auipc	a4,0x20
    80002296:	14e70713          	addi	a4,a4,334 # 800223e0 <bcache+0x8268>
    8000229a:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    8000229c:	2b87b703          	ld	a4,696(a5)
    800022a0:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    800022a2:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    800022a6:	00018517          	auipc	a0,0x18
    800022aa:	ed250513          	addi	a0,a0,-302 # 8001a178 <bcache>
    800022ae:	3f5030ef          	jal	80005ea2 <release>
}
    800022b2:	60e2                	ld	ra,24(sp)
    800022b4:	6442                	ld	s0,16(sp)
    800022b6:	64a2                	ld	s1,8(sp)
    800022b8:	6902                	ld	s2,0(sp)
    800022ba:	6105                	addi	sp,sp,32
    800022bc:	8082                	ret
    panic("brelse");
    800022be:	00005517          	auipc	a0,0x5
    800022c2:	0a250513          	addi	a0,a0,162 # 80007360 <etext+0x360>
    800022c6:	089030ef          	jal	80005b4e <panic>

00000000800022ca <bpin>:

void
bpin(struct buf *b) {
    800022ca:	1101                	addi	sp,sp,-32
    800022cc:	ec06                	sd	ra,24(sp)
    800022ce:	e822                	sd	s0,16(sp)
    800022d0:	e426                	sd	s1,8(sp)
    800022d2:	1000                	addi	s0,sp,32
    800022d4:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    800022d6:	00018517          	auipc	a0,0x18
    800022da:	ea250513          	addi	a0,a0,-350 # 8001a178 <bcache>
    800022de:	32d030ef          	jal	80005e0a <acquire>
  b->refcnt++;
    800022e2:	40bc                	lw	a5,64(s1)
    800022e4:	2785                	addiw	a5,a5,1
    800022e6:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    800022e8:	00018517          	auipc	a0,0x18
    800022ec:	e9050513          	addi	a0,a0,-368 # 8001a178 <bcache>
    800022f0:	3b3030ef          	jal	80005ea2 <release>
}
    800022f4:	60e2                	ld	ra,24(sp)
    800022f6:	6442                	ld	s0,16(sp)
    800022f8:	64a2                	ld	s1,8(sp)
    800022fa:	6105                	addi	sp,sp,32
    800022fc:	8082                	ret

00000000800022fe <bunpin>:

void
bunpin(struct buf *b) {
    800022fe:	1101                	addi	sp,sp,-32
    80002300:	ec06                	sd	ra,24(sp)
    80002302:	e822                	sd	s0,16(sp)
    80002304:	e426                	sd	s1,8(sp)
    80002306:	1000                	addi	s0,sp,32
    80002308:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    8000230a:	00018517          	auipc	a0,0x18
    8000230e:	e6e50513          	addi	a0,a0,-402 # 8001a178 <bcache>
    80002312:	2f9030ef          	jal	80005e0a <acquire>
  b->refcnt--;
    80002316:	40bc                	lw	a5,64(s1)
    80002318:	37fd                	addiw	a5,a5,-1
    8000231a:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    8000231c:	00018517          	auipc	a0,0x18
    80002320:	e5c50513          	addi	a0,a0,-420 # 8001a178 <bcache>
    80002324:	37f030ef          	jal	80005ea2 <release>
}
    80002328:	60e2                	ld	ra,24(sp)
    8000232a:	6442                	ld	s0,16(sp)
    8000232c:	64a2                	ld	s1,8(sp)
    8000232e:	6105                	addi	sp,sp,32
    80002330:	8082                	ret

0000000080002332 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002332:	1101                	addi	sp,sp,-32
    80002334:	ec06                	sd	ra,24(sp)
    80002336:	e822                	sd	s0,16(sp)
    80002338:	e426                	sd	s1,8(sp)
    8000233a:	e04a                	sd	s2,0(sp)
    8000233c:	1000                	addi	s0,sp,32
    8000233e:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002340:	00d5d59b          	srliw	a1,a1,0xd
    80002344:	00020797          	auipc	a5,0x20
    80002348:	5107a783          	lw	a5,1296(a5) # 80022854 <sb+0x1c>
    8000234c:	9dbd                	addw	a1,a1,a5
    8000234e:	dedff0ef          	jal	8000213a <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002352:	0074f713          	andi	a4,s1,7
    80002356:	4785                	li	a5,1
    80002358:	00e797bb          	sllw	a5,a5,a4
  if((bp->data[bi/8] & m) == 0)
    8000235c:	14ce                	slli	s1,s1,0x33
    8000235e:	90d9                	srli	s1,s1,0x36
    80002360:	00950733          	add	a4,a0,s1
    80002364:	05874703          	lbu	a4,88(a4)
    80002368:	00e7f6b3          	and	a3,a5,a4
    8000236c:	c29d                	beqz	a3,80002392 <bfree+0x60>
    8000236e:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002370:	94aa                	add	s1,s1,a0
    80002372:	fff7c793          	not	a5,a5
    80002376:	8f7d                	and	a4,a4,a5
    80002378:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    8000237c:	7f9000ef          	jal	80003374 <log_write>
  brelse(bp);
    80002380:	854a                	mv	a0,s2
    80002382:	ec1ff0ef          	jal	80002242 <brelse>
}
    80002386:	60e2                	ld	ra,24(sp)
    80002388:	6442                	ld	s0,16(sp)
    8000238a:	64a2                	ld	s1,8(sp)
    8000238c:	6902                	ld	s2,0(sp)
    8000238e:	6105                	addi	sp,sp,32
    80002390:	8082                	ret
    panic("freeing free block");
    80002392:	00005517          	auipc	a0,0x5
    80002396:	fd650513          	addi	a0,a0,-42 # 80007368 <etext+0x368>
    8000239a:	7b4030ef          	jal	80005b4e <panic>

000000008000239e <balloc>:
{
    8000239e:	711d                	addi	sp,sp,-96
    800023a0:	ec86                	sd	ra,88(sp)
    800023a2:	e8a2                	sd	s0,80(sp)
    800023a4:	e4a6                	sd	s1,72(sp)
    800023a6:	1080                	addi	s0,sp,96
  for(b = 0; b < sb.size; b += BPB){
    800023a8:	00020797          	auipc	a5,0x20
    800023ac:	4947a783          	lw	a5,1172(a5) # 8002283c <sb+0x4>
    800023b0:	0e078f63          	beqz	a5,800024ae <balloc+0x110>
    800023b4:	e0ca                	sd	s2,64(sp)
    800023b6:	fc4e                	sd	s3,56(sp)
    800023b8:	f852                	sd	s4,48(sp)
    800023ba:	f456                	sd	s5,40(sp)
    800023bc:	f05a                	sd	s6,32(sp)
    800023be:	ec5e                	sd	s7,24(sp)
    800023c0:	e862                	sd	s8,16(sp)
    800023c2:	e466                	sd	s9,8(sp)
    800023c4:	8baa                	mv	s7,a0
    800023c6:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    800023c8:	00020b17          	auipc	s6,0x20
    800023cc:	470b0b13          	addi	s6,s6,1136 # 80022838 <sb>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800023d0:	4c01                	li	s8,0
      m = 1 << (bi % 8);
    800023d2:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    800023d4:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    800023d6:	6c89                	lui	s9,0x2
    800023d8:	a0b5                	j	80002444 <balloc+0xa6>
        bp->data[bi/8] |= m;  // Mark block in use.
    800023da:	97ca                	add	a5,a5,s2
    800023dc:	8e55                	or	a2,a2,a3
    800023de:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    800023e2:	854a                	mv	a0,s2
    800023e4:	791000ef          	jal	80003374 <log_write>
        brelse(bp);
    800023e8:	854a                	mv	a0,s2
    800023ea:	e59ff0ef          	jal	80002242 <brelse>
  bp = bread(dev, bno);
    800023ee:	85a6                	mv	a1,s1
    800023f0:	855e                	mv	a0,s7
    800023f2:	d49ff0ef          	jal	8000213a <bread>
    800023f6:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    800023f8:	40000613          	li	a2,1024
    800023fc:	4581                	li	a1,0
    800023fe:	05850513          	addi	a0,a0,88
    80002402:	d4dfd0ef          	jal	8000014e <memset>
  log_write(bp);
    80002406:	854a                	mv	a0,s2
    80002408:	76d000ef          	jal	80003374 <log_write>
  brelse(bp);
    8000240c:	854a                	mv	a0,s2
    8000240e:	e35ff0ef          	jal	80002242 <brelse>
}
    80002412:	6906                	ld	s2,64(sp)
    80002414:	79e2                	ld	s3,56(sp)
    80002416:	7a42                	ld	s4,48(sp)
    80002418:	7aa2                	ld	s5,40(sp)
    8000241a:	7b02                	ld	s6,32(sp)
    8000241c:	6be2                	ld	s7,24(sp)
    8000241e:	6c42                	ld	s8,16(sp)
    80002420:	6ca2                	ld	s9,8(sp)
}
    80002422:	8526                	mv	a0,s1
    80002424:	60e6                	ld	ra,88(sp)
    80002426:	6446                	ld	s0,80(sp)
    80002428:	64a6                	ld	s1,72(sp)
    8000242a:	6125                	addi	sp,sp,96
    8000242c:	8082                	ret
    brelse(bp);
    8000242e:	854a                	mv	a0,s2
    80002430:	e13ff0ef          	jal	80002242 <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80002434:	015c87bb          	addw	a5,s9,s5
    80002438:	00078a9b          	sext.w	s5,a5
    8000243c:	004b2703          	lw	a4,4(s6)
    80002440:	04eaff63          	bgeu	s5,a4,8000249e <balloc+0x100>
    bp = bread(dev, BBLOCK(b, sb));
    80002444:	41fad79b          	sraiw	a5,s5,0x1f
    80002448:	0137d79b          	srliw	a5,a5,0x13
    8000244c:	015787bb          	addw	a5,a5,s5
    80002450:	40d7d79b          	sraiw	a5,a5,0xd
    80002454:	01cb2583          	lw	a1,28(s6)
    80002458:	9dbd                	addw	a1,a1,a5
    8000245a:	855e                	mv	a0,s7
    8000245c:	cdfff0ef          	jal	8000213a <bread>
    80002460:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002462:	004b2503          	lw	a0,4(s6)
    80002466:	000a849b          	sext.w	s1,s5
    8000246a:	8762                	mv	a4,s8
    8000246c:	fca4f1e3          	bgeu	s1,a0,8000242e <balloc+0x90>
      m = 1 << (bi % 8);
    80002470:	00777693          	andi	a3,a4,7
    80002474:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80002478:	41f7579b          	sraiw	a5,a4,0x1f
    8000247c:	01d7d79b          	srliw	a5,a5,0x1d
    80002480:	9fb9                	addw	a5,a5,a4
    80002482:	4037d79b          	sraiw	a5,a5,0x3
    80002486:	00f90633          	add	a2,s2,a5
    8000248a:	05864603          	lbu	a2,88(a2)
    8000248e:	00c6f5b3          	and	a1,a3,a2
    80002492:	d5a1                	beqz	a1,800023da <balloc+0x3c>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002494:	2705                	addiw	a4,a4,1
    80002496:	2485                	addiw	s1,s1,1
    80002498:	fd471ae3          	bne	a4,s4,8000246c <balloc+0xce>
    8000249c:	bf49                	j	8000242e <balloc+0x90>
    8000249e:	6906                	ld	s2,64(sp)
    800024a0:	79e2                	ld	s3,56(sp)
    800024a2:	7a42                	ld	s4,48(sp)
    800024a4:	7aa2                	ld	s5,40(sp)
    800024a6:	7b02                	ld	s6,32(sp)
    800024a8:	6be2                	ld	s7,24(sp)
    800024aa:	6c42                	ld	s8,16(sp)
    800024ac:	6ca2                	ld	s9,8(sp)
  printf("balloc: out of blocks\n");
    800024ae:	00005517          	auipc	a0,0x5
    800024b2:	ed250513          	addi	a0,a0,-302 # 80007380 <etext+0x380>
    800024b6:	3b2030ef          	jal	80005868 <printf>
  return 0;
    800024ba:	4481                	li	s1,0
    800024bc:	b79d                	j	80002422 <balloc+0x84>

00000000800024be <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    800024be:	7179                	addi	sp,sp,-48
    800024c0:	f406                	sd	ra,40(sp)
    800024c2:	f022                	sd	s0,32(sp)
    800024c4:	ec26                	sd	s1,24(sp)
    800024c6:	e84a                	sd	s2,16(sp)
    800024c8:	e44e                	sd	s3,8(sp)
    800024ca:	1800                	addi	s0,sp,48
    800024cc:	89aa                	mv	s3,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    800024ce:	47ad                	li	a5,11
    800024d0:	02b7e663          	bltu	a5,a1,800024fc <bmap+0x3e>
    if((addr = ip->addrs[bn]) == 0){
    800024d4:	02059793          	slli	a5,a1,0x20
    800024d8:	01e7d593          	srli	a1,a5,0x1e
    800024dc:	00b504b3          	add	s1,a0,a1
    800024e0:	0504a903          	lw	s2,80(s1)
    800024e4:	06091a63          	bnez	s2,80002558 <bmap+0x9a>
      addr = balloc(ip->dev);
    800024e8:	4108                	lw	a0,0(a0)
    800024ea:	eb5ff0ef          	jal	8000239e <balloc>
    800024ee:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    800024f2:	06090363          	beqz	s2,80002558 <bmap+0x9a>
        return 0;
      ip->addrs[bn] = addr;
    800024f6:	0524a823          	sw	s2,80(s1)
    800024fa:	a8b9                	j	80002558 <bmap+0x9a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800024fc:	ff45849b          	addiw	s1,a1,-12
    80002500:	0004871b          	sext.w	a4,s1

  if(bn < NINDIRECT){
    80002504:	0ff00793          	li	a5,255
    80002508:	06e7ee63          	bltu	a5,a4,80002584 <bmap+0xc6>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    8000250c:	08052903          	lw	s2,128(a0)
    80002510:	00091d63          	bnez	s2,8000252a <bmap+0x6c>
      addr = balloc(ip->dev);
    80002514:	4108                	lw	a0,0(a0)
    80002516:	e89ff0ef          	jal	8000239e <balloc>
    8000251a:	0005091b          	sext.w	s2,a0
      if(addr == 0)
    8000251e:	02090d63          	beqz	s2,80002558 <bmap+0x9a>
    80002522:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    80002524:	0929a023          	sw	s2,128(s3)
    80002528:	a011                	j	8000252c <bmap+0x6e>
    8000252a:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    8000252c:	85ca                	mv	a1,s2
    8000252e:	0009a503          	lw	a0,0(s3)
    80002532:	c09ff0ef          	jal	8000213a <bread>
    80002536:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    80002538:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    8000253c:	02049713          	slli	a4,s1,0x20
    80002540:	01e75593          	srli	a1,a4,0x1e
    80002544:	00b784b3          	add	s1,a5,a1
    80002548:	0004a903          	lw	s2,0(s1)
    8000254c:	00090e63          	beqz	s2,80002568 <bmap+0xaa>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    80002550:	8552                	mv	a0,s4
    80002552:	cf1ff0ef          	jal	80002242 <brelse>
    return addr;
    80002556:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80002558:	854a                	mv	a0,s2
    8000255a:	70a2                	ld	ra,40(sp)
    8000255c:	7402                	ld	s0,32(sp)
    8000255e:	64e2                	ld	s1,24(sp)
    80002560:	6942                	ld	s2,16(sp)
    80002562:	69a2                	ld	s3,8(sp)
    80002564:	6145                	addi	sp,sp,48
    80002566:	8082                	ret
      addr = balloc(ip->dev);
    80002568:	0009a503          	lw	a0,0(s3)
    8000256c:	e33ff0ef          	jal	8000239e <balloc>
    80002570:	0005091b          	sext.w	s2,a0
      if(addr){
    80002574:	fc090ee3          	beqz	s2,80002550 <bmap+0x92>
        a[bn] = addr;
    80002578:	0124a023          	sw	s2,0(s1)
        log_write(bp);
    8000257c:	8552                	mv	a0,s4
    8000257e:	5f7000ef          	jal	80003374 <log_write>
    80002582:	b7f9                	j	80002550 <bmap+0x92>
    80002584:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    80002586:	00005517          	auipc	a0,0x5
    8000258a:	e1250513          	addi	a0,a0,-494 # 80007398 <etext+0x398>
    8000258e:	5c0030ef          	jal	80005b4e <panic>

0000000080002592 <iget>:
{
    80002592:	7179                	addi	sp,sp,-48
    80002594:	f406                	sd	ra,40(sp)
    80002596:	f022                	sd	s0,32(sp)
    80002598:	ec26                	sd	s1,24(sp)
    8000259a:	e84a                	sd	s2,16(sp)
    8000259c:	e44e                	sd	s3,8(sp)
    8000259e:	e052                	sd	s4,0(sp)
    800025a0:	1800                	addi	s0,sp,48
    800025a2:	89aa                	mv	s3,a0
    800025a4:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    800025a6:	00020517          	auipc	a0,0x20
    800025aa:	2b250513          	addi	a0,a0,690 # 80022858 <itable>
    800025ae:	05d030ef          	jal	80005e0a <acquire>
  empty = 0;
    800025b2:	4901                	li	s2,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800025b4:	00020497          	auipc	s1,0x20
    800025b8:	2bc48493          	addi	s1,s1,700 # 80022870 <itable+0x18>
    800025bc:	00022697          	auipc	a3,0x22
    800025c0:	d4468693          	addi	a3,a3,-700 # 80024300 <log>
    800025c4:	a039                	j	800025d2 <iget+0x40>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800025c6:	02090963          	beqz	s2,800025f8 <iget+0x66>
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    800025ca:	08848493          	addi	s1,s1,136
    800025ce:	02d48863          	beq	s1,a3,800025fe <iget+0x6c>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    800025d2:	449c                	lw	a5,8(s1)
    800025d4:	fef059e3          	blez	a5,800025c6 <iget+0x34>
    800025d8:	4098                	lw	a4,0(s1)
    800025da:	ff3716e3          	bne	a4,s3,800025c6 <iget+0x34>
    800025de:	40d8                	lw	a4,4(s1)
    800025e0:	ff4713e3          	bne	a4,s4,800025c6 <iget+0x34>
      ip->ref++;
    800025e4:	2785                	addiw	a5,a5,1
    800025e6:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    800025e8:	00020517          	auipc	a0,0x20
    800025ec:	27050513          	addi	a0,a0,624 # 80022858 <itable>
    800025f0:	0b3030ef          	jal	80005ea2 <release>
      return ip;
    800025f4:	8926                	mv	s2,s1
    800025f6:	a02d                	j	80002620 <iget+0x8e>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    800025f8:	fbe9                	bnez	a5,800025ca <iget+0x38>
      empty = ip;
    800025fa:	8926                	mv	s2,s1
    800025fc:	b7f9                	j	800025ca <iget+0x38>
  if(empty == 0)
    800025fe:	02090a63          	beqz	s2,80002632 <iget+0xa0>
  ip->dev = dev;
    80002602:	01392023          	sw	s3,0(s2)
  ip->inum = inum;
    80002606:	01492223          	sw	s4,4(s2)
  ip->ref = 1;
    8000260a:	4785                	li	a5,1
    8000260c:	00f92423          	sw	a5,8(s2)
  ip->valid = 0;
    80002610:	04092023          	sw	zero,64(s2)
  release(&itable.lock);
    80002614:	00020517          	auipc	a0,0x20
    80002618:	24450513          	addi	a0,a0,580 # 80022858 <itable>
    8000261c:	087030ef          	jal	80005ea2 <release>
}
    80002620:	854a                	mv	a0,s2
    80002622:	70a2                	ld	ra,40(sp)
    80002624:	7402                	ld	s0,32(sp)
    80002626:	64e2                	ld	s1,24(sp)
    80002628:	6942                	ld	s2,16(sp)
    8000262a:	69a2                	ld	s3,8(sp)
    8000262c:	6a02                	ld	s4,0(sp)
    8000262e:	6145                	addi	sp,sp,48
    80002630:	8082                	ret
    panic("iget: no inodes");
    80002632:	00005517          	auipc	a0,0x5
    80002636:	d7e50513          	addi	a0,a0,-642 # 800073b0 <etext+0x3b0>
    8000263a:	514030ef          	jal	80005b4e <panic>

000000008000263e <iinit>:
{
    8000263e:	7179                	addi	sp,sp,-48
    80002640:	f406                	sd	ra,40(sp)
    80002642:	f022                	sd	s0,32(sp)
    80002644:	ec26                	sd	s1,24(sp)
    80002646:	e84a                	sd	s2,16(sp)
    80002648:	e44e                	sd	s3,8(sp)
    8000264a:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    8000264c:	00005597          	auipc	a1,0x5
    80002650:	d7458593          	addi	a1,a1,-652 # 800073c0 <etext+0x3c0>
    80002654:	00020517          	auipc	a0,0x20
    80002658:	20450513          	addi	a0,a0,516 # 80022858 <itable>
    8000265c:	72e030ef          	jal	80005d8a <initlock>
  for(i = 0; i < NINODE; i++) {
    80002660:	00020497          	auipc	s1,0x20
    80002664:	22048493          	addi	s1,s1,544 # 80022880 <itable+0x28>
    80002668:	00022997          	auipc	s3,0x22
    8000266c:	ca898993          	addi	s3,s3,-856 # 80024310 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80002670:	00005917          	auipc	s2,0x5
    80002674:	d5890913          	addi	s2,s2,-680 # 800073c8 <etext+0x3c8>
    80002678:	85ca                	mv	a1,s2
    8000267a:	8526                	mv	a0,s1
    8000267c:	5bb000ef          	jal	80003436 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80002680:	08848493          	addi	s1,s1,136
    80002684:	ff349ae3          	bne	s1,s3,80002678 <iinit+0x3a>
}
    80002688:	70a2                	ld	ra,40(sp)
    8000268a:	7402                	ld	s0,32(sp)
    8000268c:	64e2                	ld	s1,24(sp)
    8000268e:	6942                	ld	s2,16(sp)
    80002690:	69a2                	ld	s3,8(sp)
    80002692:	6145                	addi	sp,sp,48
    80002694:	8082                	ret

0000000080002696 <ialloc>:
{
    80002696:	7139                	addi	sp,sp,-64
    80002698:	fc06                	sd	ra,56(sp)
    8000269a:	f822                	sd	s0,48(sp)
    8000269c:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    8000269e:	00020717          	auipc	a4,0x20
    800026a2:	1a672703          	lw	a4,422(a4) # 80022844 <sb+0xc>
    800026a6:	4785                	li	a5,1
    800026a8:	06e7f063          	bgeu	a5,a4,80002708 <ialloc+0x72>
    800026ac:	f426                	sd	s1,40(sp)
    800026ae:	f04a                	sd	s2,32(sp)
    800026b0:	ec4e                	sd	s3,24(sp)
    800026b2:	e852                	sd	s4,16(sp)
    800026b4:	e456                	sd	s5,8(sp)
    800026b6:	e05a                	sd	s6,0(sp)
    800026b8:	8aaa                	mv	s5,a0
    800026ba:	8b2e                	mv	s6,a1
    800026bc:	4905                	li	s2,1
    bp = bread(dev, IBLOCK(inum, sb));
    800026be:	00020a17          	auipc	s4,0x20
    800026c2:	17aa0a13          	addi	s4,s4,378 # 80022838 <sb>
    800026c6:	00495593          	srli	a1,s2,0x4
    800026ca:	018a2783          	lw	a5,24(s4)
    800026ce:	9dbd                	addw	a1,a1,a5
    800026d0:	8556                	mv	a0,s5
    800026d2:	a69ff0ef          	jal	8000213a <bread>
    800026d6:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    800026d8:	05850993          	addi	s3,a0,88
    800026dc:	00f97793          	andi	a5,s2,15
    800026e0:	079a                	slli	a5,a5,0x6
    800026e2:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    800026e4:	00099783          	lh	a5,0(s3)
    800026e8:	cb9d                	beqz	a5,8000271e <ialloc+0x88>
    brelse(bp);
    800026ea:	b59ff0ef          	jal	80002242 <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    800026ee:	0905                	addi	s2,s2,1
    800026f0:	00ca2703          	lw	a4,12(s4)
    800026f4:	0009079b          	sext.w	a5,s2
    800026f8:	fce7e7e3          	bltu	a5,a4,800026c6 <ialloc+0x30>
    800026fc:	74a2                	ld	s1,40(sp)
    800026fe:	7902                	ld	s2,32(sp)
    80002700:	69e2                	ld	s3,24(sp)
    80002702:	6a42                	ld	s4,16(sp)
    80002704:	6aa2                	ld	s5,8(sp)
    80002706:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    80002708:	00005517          	auipc	a0,0x5
    8000270c:	cc850513          	addi	a0,a0,-824 # 800073d0 <etext+0x3d0>
    80002710:	158030ef          	jal	80005868 <printf>
  return 0;
    80002714:	4501                	li	a0,0
}
    80002716:	70e2                	ld	ra,56(sp)
    80002718:	7442                	ld	s0,48(sp)
    8000271a:	6121                	addi	sp,sp,64
    8000271c:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    8000271e:	04000613          	li	a2,64
    80002722:	4581                	li	a1,0
    80002724:	854e                	mv	a0,s3
    80002726:	a29fd0ef          	jal	8000014e <memset>
      dip->type = type;
    8000272a:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    8000272e:	8526                	mv	a0,s1
    80002730:	445000ef          	jal	80003374 <log_write>
      brelse(bp);
    80002734:	8526                	mv	a0,s1
    80002736:	b0dff0ef          	jal	80002242 <brelse>
      return iget(dev, inum);
    8000273a:	0009059b          	sext.w	a1,s2
    8000273e:	8556                	mv	a0,s5
    80002740:	e53ff0ef          	jal	80002592 <iget>
    80002744:	74a2                	ld	s1,40(sp)
    80002746:	7902                	ld	s2,32(sp)
    80002748:	69e2                	ld	s3,24(sp)
    8000274a:	6a42                	ld	s4,16(sp)
    8000274c:	6aa2                	ld	s5,8(sp)
    8000274e:	6b02                	ld	s6,0(sp)
    80002750:	b7d9                	j	80002716 <ialloc+0x80>

0000000080002752 <iupdate>:
{
    80002752:	1101                	addi	sp,sp,-32
    80002754:	ec06                	sd	ra,24(sp)
    80002756:	e822                	sd	s0,16(sp)
    80002758:	e426                	sd	s1,8(sp)
    8000275a:	e04a                	sd	s2,0(sp)
    8000275c:	1000                	addi	s0,sp,32
    8000275e:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80002760:	415c                	lw	a5,4(a0)
    80002762:	0047d79b          	srliw	a5,a5,0x4
    80002766:	00020597          	auipc	a1,0x20
    8000276a:	0ea5a583          	lw	a1,234(a1) # 80022850 <sb+0x18>
    8000276e:	9dbd                	addw	a1,a1,a5
    80002770:	4108                	lw	a0,0(a0)
    80002772:	9c9ff0ef          	jal	8000213a <bread>
    80002776:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    80002778:	05850793          	addi	a5,a0,88
    8000277c:	40d8                	lw	a4,4(s1)
    8000277e:	8b3d                	andi	a4,a4,15
    80002780:	071a                	slli	a4,a4,0x6
    80002782:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80002784:	04449703          	lh	a4,68(s1)
    80002788:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    8000278c:	04649703          	lh	a4,70(s1)
    80002790:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80002794:	04849703          	lh	a4,72(s1)
    80002798:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    8000279c:	04a49703          	lh	a4,74(s1)
    800027a0:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    800027a4:	44f8                	lw	a4,76(s1)
    800027a6:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    800027a8:	03400613          	li	a2,52
    800027ac:	05048593          	addi	a1,s1,80
    800027b0:	00c78513          	addi	a0,a5,12
    800027b4:	9f7fd0ef          	jal	800001aa <memmove>
  log_write(bp);
    800027b8:	854a                	mv	a0,s2
    800027ba:	3bb000ef          	jal	80003374 <log_write>
  brelse(bp);
    800027be:	854a                	mv	a0,s2
    800027c0:	a83ff0ef          	jal	80002242 <brelse>
}
    800027c4:	60e2                	ld	ra,24(sp)
    800027c6:	6442                	ld	s0,16(sp)
    800027c8:	64a2                	ld	s1,8(sp)
    800027ca:	6902                	ld	s2,0(sp)
    800027cc:	6105                	addi	sp,sp,32
    800027ce:	8082                	ret

00000000800027d0 <idup>:
{
    800027d0:	1101                	addi	sp,sp,-32
    800027d2:	ec06                	sd	ra,24(sp)
    800027d4:	e822                	sd	s0,16(sp)
    800027d6:	e426                	sd	s1,8(sp)
    800027d8:	1000                	addi	s0,sp,32
    800027da:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    800027dc:	00020517          	auipc	a0,0x20
    800027e0:	07c50513          	addi	a0,a0,124 # 80022858 <itable>
    800027e4:	626030ef          	jal	80005e0a <acquire>
  ip->ref++;
    800027e8:	449c                	lw	a5,8(s1)
    800027ea:	2785                	addiw	a5,a5,1
    800027ec:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800027ee:	00020517          	auipc	a0,0x20
    800027f2:	06a50513          	addi	a0,a0,106 # 80022858 <itable>
    800027f6:	6ac030ef          	jal	80005ea2 <release>
}
    800027fa:	8526                	mv	a0,s1
    800027fc:	60e2                	ld	ra,24(sp)
    800027fe:	6442                	ld	s0,16(sp)
    80002800:	64a2                	ld	s1,8(sp)
    80002802:	6105                	addi	sp,sp,32
    80002804:	8082                	ret

0000000080002806 <ilock>:
{
    80002806:	1101                	addi	sp,sp,-32
    80002808:	ec06                	sd	ra,24(sp)
    8000280a:	e822                	sd	s0,16(sp)
    8000280c:	e426                	sd	s1,8(sp)
    8000280e:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    80002810:	cd19                	beqz	a0,8000282e <ilock+0x28>
    80002812:	84aa                	mv	s1,a0
    80002814:	451c                	lw	a5,8(a0)
    80002816:	00f05c63          	blez	a5,8000282e <ilock+0x28>
  acquiresleep(&ip->lock);
    8000281a:	0541                	addi	a0,a0,16
    8000281c:	451000ef          	jal	8000346c <acquiresleep>
  if(ip->valid == 0){
    80002820:	40bc                	lw	a5,64(s1)
    80002822:	cf89                	beqz	a5,8000283c <ilock+0x36>
}
    80002824:	60e2                	ld	ra,24(sp)
    80002826:	6442                	ld	s0,16(sp)
    80002828:	64a2                	ld	s1,8(sp)
    8000282a:	6105                	addi	sp,sp,32
    8000282c:	8082                	ret
    8000282e:	e04a                	sd	s2,0(sp)
    panic("ilock");
    80002830:	00005517          	auipc	a0,0x5
    80002834:	bb850513          	addi	a0,a0,-1096 # 800073e8 <etext+0x3e8>
    80002838:	316030ef          	jal	80005b4e <panic>
    8000283c:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    8000283e:	40dc                	lw	a5,4(s1)
    80002840:	0047d79b          	srliw	a5,a5,0x4
    80002844:	00020597          	auipc	a1,0x20
    80002848:	00c5a583          	lw	a1,12(a1) # 80022850 <sb+0x18>
    8000284c:	9dbd                	addw	a1,a1,a5
    8000284e:	4088                	lw	a0,0(s1)
    80002850:	8ebff0ef          	jal	8000213a <bread>
    80002854:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    80002856:	05850593          	addi	a1,a0,88
    8000285a:	40dc                	lw	a5,4(s1)
    8000285c:	8bbd                	andi	a5,a5,15
    8000285e:	079a                	slli	a5,a5,0x6
    80002860:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80002862:	00059783          	lh	a5,0(a1)
    80002866:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000286a:	00259783          	lh	a5,2(a1)
    8000286e:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80002872:	00459783          	lh	a5,4(a1)
    80002876:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000287a:	00659783          	lh	a5,6(a1)
    8000287e:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80002882:	459c                	lw	a5,8(a1)
    80002884:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    80002886:	03400613          	li	a2,52
    8000288a:	05b1                	addi	a1,a1,12
    8000288c:	05048513          	addi	a0,s1,80
    80002890:	91bfd0ef          	jal	800001aa <memmove>
    brelse(bp);
    80002894:	854a                	mv	a0,s2
    80002896:	9adff0ef          	jal	80002242 <brelse>
    ip->valid = 1;
    8000289a:	4785                	li	a5,1
    8000289c:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    8000289e:	04449783          	lh	a5,68(s1)
    800028a2:	c399                	beqz	a5,800028a8 <ilock+0xa2>
    800028a4:	6902                	ld	s2,0(sp)
    800028a6:	bfbd                	j	80002824 <ilock+0x1e>
      panic("ilock: no type");
    800028a8:	00005517          	auipc	a0,0x5
    800028ac:	b4850513          	addi	a0,a0,-1208 # 800073f0 <etext+0x3f0>
    800028b0:	29e030ef          	jal	80005b4e <panic>

00000000800028b4 <iunlock>:
{
    800028b4:	1101                	addi	sp,sp,-32
    800028b6:	ec06                	sd	ra,24(sp)
    800028b8:	e822                	sd	s0,16(sp)
    800028ba:	e426                	sd	s1,8(sp)
    800028bc:	e04a                	sd	s2,0(sp)
    800028be:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    800028c0:	c505                	beqz	a0,800028e8 <iunlock+0x34>
    800028c2:	84aa                	mv	s1,a0
    800028c4:	01050913          	addi	s2,a0,16
    800028c8:	854a                	mv	a0,s2
    800028ca:	421000ef          	jal	800034ea <holdingsleep>
    800028ce:	cd09                	beqz	a0,800028e8 <iunlock+0x34>
    800028d0:	449c                	lw	a5,8(s1)
    800028d2:	00f05b63          	blez	a5,800028e8 <iunlock+0x34>
  releasesleep(&ip->lock);
    800028d6:	854a                	mv	a0,s2
    800028d8:	3db000ef          	jal	800034b2 <releasesleep>
}
    800028dc:	60e2                	ld	ra,24(sp)
    800028de:	6442                	ld	s0,16(sp)
    800028e0:	64a2                	ld	s1,8(sp)
    800028e2:	6902                	ld	s2,0(sp)
    800028e4:	6105                	addi	sp,sp,32
    800028e6:	8082                	ret
    panic("iunlock");
    800028e8:	00005517          	auipc	a0,0x5
    800028ec:	b1850513          	addi	a0,a0,-1256 # 80007400 <etext+0x400>
    800028f0:	25e030ef          	jal	80005b4e <panic>

00000000800028f4 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    800028f4:	7179                	addi	sp,sp,-48
    800028f6:	f406                	sd	ra,40(sp)
    800028f8:	f022                	sd	s0,32(sp)
    800028fa:	ec26                	sd	s1,24(sp)
    800028fc:	e84a                	sd	s2,16(sp)
    800028fe:	e44e                	sd	s3,8(sp)
    80002900:	1800                	addi	s0,sp,48
    80002902:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    80002904:	05050493          	addi	s1,a0,80
    80002908:	08050913          	addi	s2,a0,128
    8000290c:	a021                	j	80002914 <itrunc+0x20>
    8000290e:	0491                	addi	s1,s1,4
    80002910:	01248b63          	beq	s1,s2,80002926 <itrunc+0x32>
    if(ip->addrs[i]){
    80002914:	408c                	lw	a1,0(s1)
    80002916:	dde5                	beqz	a1,8000290e <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    80002918:	0009a503          	lw	a0,0(s3)
    8000291c:	a17ff0ef          	jal	80002332 <bfree>
      ip->addrs[i] = 0;
    80002920:	0004a023          	sw	zero,0(s1)
    80002924:	b7ed                	j	8000290e <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    80002926:	0809a583          	lw	a1,128(s3)
    8000292a:	ed89                	bnez	a1,80002944 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    8000292c:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    80002930:	854e                	mv	a0,s3
    80002932:	e21ff0ef          	jal	80002752 <iupdate>
}
    80002936:	70a2                	ld	ra,40(sp)
    80002938:	7402                	ld	s0,32(sp)
    8000293a:	64e2                	ld	s1,24(sp)
    8000293c:	6942                	ld	s2,16(sp)
    8000293e:	69a2                	ld	s3,8(sp)
    80002940:	6145                	addi	sp,sp,48
    80002942:	8082                	ret
    80002944:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    80002946:	0009a503          	lw	a0,0(s3)
    8000294a:	ff0ff0ef          	jal	8000213a <bread>
    8000294e:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    80002950:	05850493          	addi	s1,a0,88
    80002954:	45850913          	addi	s2,a0,1112
    80002958:	a021                	j	80002960 <itrunc+0x6c>
    8000295a:	0491                	addi	s1,s1,4
    8000295c:	01248963          	beq	s1,s2,8000296e <itrunc+0x7a>
      if(a[j])
    80002960:	408c                	lw	a1,0(s1)
    80002962:	dde5                	beqz	a1,8000295a <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80002964:	0009a503          	lw	a0,0(s3)
    80002968:	9cbff0ef          	jal	80002332 <bfree>
    8000296c:	b7fd                	j	8000295a <itrunc+0x66>
    brelse(bp);
    8000296e:	8552                	mv	a0,s4
    80002970:	8d3ff0ef          	jal	80002242 <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80002974:	0809a583          	lw	a1,128(s3)
    80002978:	0009a503          	lw	a0,0(s3)
    8000297c:	9b7ff0ef          	jal	80002332 <bfree>
    ip->addrs[NDIRECT] = 0;
    80002980:	0809a023          	sw	zero,128(s3)
    80002984:	6a02                	ld	s4,0(sp)
    80002986:	b75d                	j	8000292c <itrunc+0x38>

0000000080002988 <iput>:
{
    80002988:	1101                	addi	sp,sp,-32
    8000298a:	ec06                	sd	ra,24(sp)
    8000298c:	e822                	sd	s0,16(sp)
    8000298e:	e426                	sd	s1,8(sp)
    80002990:	1000                	addi	s0,sp,32
    80002992:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80002994:	00020517          	auipc	a0,0x20
    80002998:	ec450513          	addi	a0,a0,-316 # 80022858 <itable>
    8000299c:	46e030ef          	jal	80005e0a <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800029a0:	4498                	lw	a4,8(s1)
    800029a2:	4785                	li	a5,1
    800029a4:	02f70063          	beq	a4,a5,800029c4 <iput+0x3c>
  ip->ref--;
    800029a8:	449c                	lw	a5,8(s1)
    800029aa:	37fd                	addiw	a5,a5,-1
    800029ac:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    800029ae:	00020517          	auipc	a0,0x20
    800029b2:	eaa50513          	addi	a0,a0,-342 # 80022858 <itable>
    800029b6:	4ec030ef          	jal	80005ea2 <release>
}
    800029ba:	60e2                	ld	ra,24(sp)
    800029bc:	6442                	ld	s0,16(sp)
    800029be:	64a2                	ld	s1,8(sp)
    800029c0:	6105                	addi	sp,sp,32
    800029c2:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    800029c4:	40bc                	lw	a5,64(s1)
    800029c6:	d3ed                	beqz	a5,800029a8 <iput+0x20>
    800029c8:	04a49783          	lh	a5,74(s1)
    800029cc:	fff1                	bnez	a5,800029a8 <iput+0x20>
    800029ce:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    800029d0:	01048913          	addi	s2,s1,16
    800029d4:	854a                	mv	a0,s2
    800029d6:	297000ef          	jal	8000346c <acquiresleep>
    release(&itable.lock);
    800029da:	00020517          	auipc	a0,0x20
    800029de:	e7e50513          	addi	a0,a0,-386 # 80022858 <itable>
    800029e2:	4c0030ef          	jal	80005ea2 <release>
    itrunc(ip);
    800029e6:	8526                	mv	a0,s1
    800029e8:	f0dff0ef          	jal	800028f4 <itrunc>
    ip->type = 0;
    800029ec:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    800029f0:	8526                	mv	a0,s1
    800029f2:	d61ff0ef          	jal	80002752 <iupdate>
    ip->valid = 0;
    800029f6:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800029fa:	854a                	mv	a0,s2
    800029fc:	2b7000ef          	jal	800034b2 <releasesleep>
    acquire(&itable.lock);
    80002a00:	00020517          	auipc	a0,0x20
    80002a04:	e5850513          	addi	a0,a0,-424 # 80022858 <itable>
    80002a08:	402030ef          	jal	80005e0a <acquire>
    80002a0c:	6902                	ld	s2,0(sp)
    80002a0e:	bf69                	j	800029a8 <iput+0x20>

0000000080002a10 <iunlockput>:
{
    80002a10:	1101                	addi	sp,sp,-32
    80002a12:	ec06                	sd	ra,24(sp)
    80002a14:	e822                	sd	s0,16(sp)
    80002a16:	e426                	sd	s1,8(sp)
    80002a18:	1000                	addi	s0,sp,32
    80002a1a:	84aa                	mv	s1,a0
  iunlock(ip);
    80002a1c:	e99ff0ef          	jal	800028b4 <iunlock>
  iput(ip);
    80002a20:	8526                	mv	a0,s1
    80002a22:	f67ff0ef          	jal	80002988 <iput>
}
    80002a26:	60e2                	ld	ra,24(sp)
    80002a28:	6442                	ld	s0,16(sp)
    80002a2a:	64a2                	ld	s1,8(sp)
    80002a2c:	6105                	addi	sp,sp,32
    80002a2e:	8082                	ret

0000000080002a30 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002a30:	00020717          	auipc	a4,0x20
    80002a34:	e1472703          	lw	a4,-492(a4) # 80022844 <sb+0xc>
    80002a38:	4785                	li	a5,1
    80002a3a:	0ae7ff63          	bgeu	a5,a4,80002af8 <ireclaim+0xc8>
{
    80002a3e:	7139                	addi	sp,sp,-64
    80002a40:	fc06                	sd	ra,56(sp)
    80002a42:	f822                	sd	s0,48(sp)
    80002a44:	f426                	sd	s1,40(sp)
    80002a46:	f04a                	sd	s2,32(sp)
    80002a48:	ec4e                	sd	s3,24(sp)
    80002a4a:	e852                	sd	s4,16(sp)
    80002a4c:	e456                	sd	s5,8(sp)
    80002a4e:	e05a                	sd	s6,0(sp)
    80002a50:	0080                	addi	s0,sp,64
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002a52:	4485                	li	s1,1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002a54:	00050a1b          	sext.w	s4,a0
    80002a58:	00020a97          	auipc	s5,0x20
    80002a5c:	de0a8a93          	addi	s5,s5,-544 # 80022838 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    80002a60:	00005b17          	auipc	s6,0x5
    80002a64:	9a8b0b13          	addi	s6,s6,-1624 # 80007408 <etext+0x408>
    80002a68:	a099                	j	80002aae <ireclaim+0x7e>
    80002a6a:	85ce                	mv	a1,s3
    80002a6c:	855a                	mv	a0,s6
    80002a6e:	5fb020ef          	jal	80005868 <printf>
      ip = iget(dev, inum);
    80002a72:	85ce                	mv	a1,s3
    80002a74:	8552                	mv	a0,s4
    80002a76:	b1dff0ef          	jal	80002592 <iget>
    80002a7a:	89aa                	mv	s3,a0
    brelse(bp);
    80002a7c:	854a                	mv	a0,s2
    80002a7e:	fc4ff0ef          	jal	80002242 <brelse>
    if (ip) {
    80002a82:	00098f63          	beqz	s3,80002aa0 <ireclaim+0x70>
      begin_op();
    80002a86:	76a000ef          	jal	800031f0 <begin_op>
      ilock(ip);
    80002a8a:	854e                	mv	a0,s3
    80002a8c:	d7bff0ef          	jal	80002806 <ilock>
      iunlock(ip);
    80002a90:	854e                	mv	a0,s3
    80002a92:	e23ff0ef          	jal	800028b4 <iunlock>
      iput(ip);
    80002a96:	854e                	mv	a0,s3
    80002a98:	ef1ff0ef          	jal	80002988 <iput>
      end_op();
    80002a9c:	7be000ef          	jal	8000325a <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80002aa0:	0485                	addi	s1,s1,1
    80002aa2:	00caa703          	lw	a4,12(s5)
    80002aa6:	0004879b          	sext.w	a5,s1
    80002aaa:	02e7fd63          	bgeu	a5,a4,80002ae4 <ireclaim+0xb4>
    80002aae:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80002ab2:	0044d593          	srli	a1,s1,0x4
    80002ab6:	018aa783          	lw	a5,24(s5)
    80002aba:	9dbd                	addw	a1,a1,a5
    80002abc:	8552                	mv	a0,s4
    80002abe:	e7cff0ef          	jal	8000213a <bread>
    80002ac2:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80002ac4:	05850793          	addi	a5,a0,88
    80002ac8:	00f9f713          	andi	a4,s3,15
    80002acc:	071a                	slli	a4,a4,0x6
    80002ace:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    80002ad0:	00079703          	lh	a4,0(a5)
    80002ad4:	c701                	beqz	a4,80002adc <ireclaim+0xac>
    80002ad6:	00679783          	lh	a5,6(a5)
    80002ada:	dbc1                	beqz	a5,80002a6a <ireclaim+0x3a>
    brelse(bp);
    80002adc:	854a                	mv	a0,s2
    80002ade:	f64ff0ef          	jal	80002242 <brelse>
    if (ip) {
    80002ae2:	bf7d                	j	80002aa0 <ireclaim+0x70>
}
    80002ae4:	70e2                	ld	ra,56(sp)
    80002ae6:	7442                	ld	s0,48(sp)
    80002ae8:	74a2                	ld	s1,40(sp)
    80002aea:	7902                	ld	s2,32(sp)
    80002aec:	69e2                	ld	s3,24(sp)
    80002aee:	6a42                	ld	s4,16(sp)
    80002af0:	6aa2                	ld	s5,8(sp)
    80002af2:	6b02                	ld	s6,0(sp)
    80002af4:	6121                	addi	sp,sp,64
    80002af6:	8082                	ret
    80002af8:	8082                	ret

0000000080002afa <fsinit>:
fsinit(int dev) {
    80002afa:	7179                	addi	sp,sp,-48
    80002afc:	f406                	sd	ra,40(sp)
    80002afe:	f022                	sd	s0,32(sp)
    80002b00:	ec26                	sd	s1,24(sp)
    80002b02:	e84a                	sd	s2,16(sp)
    80002b04:	e44e                	sd	s3,8(sp)
    80002b06:	1800                	addi	s0,sp,48
    80002b08:	84aa                	mv	s1,a0
  bp = bread(dev, 1);
    80002b0a:	4585                	li	a1,1
    80002b0c:	e2eff0ef          	jal	8000213a <bread>
    80002b10:	892a                	mv	s2,a0
  memmove(sb, bp->data, sizeof(*sb));
    80002b12:	00020997          	auipc	s3,0x20
    80002b16:	d2698993          	addi	s3,s3,-730 # 80022838 <sb>
    80002b1a:	02000613          	li	a2,32
    80002b1e:	05850593          	addi	a1,a0,88
    80002b22:	854e                	mv	a0,s3
    80002b24:	e86fd0ef          	jal	800001aa <memmove>
  brelse(bp);
    80002b28:	854a                	mv	a0,s2
    80002b2a:	f18ff0ef          	jal	80002242 <brelse>
  if(sb.magic != FSMAGIC)
    80002b2e:	0009a703          	lw	a4,0(s3)
    80002b32:	102037b7          	lui	a5,0x10203
    80002b36:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    80002b3a:	02f71363          	bne	a4,a5,80002b60 <fsinit+0x66>
  initlog(dev, &sb);
    80002b3e:	00020597          	auipc	a1,0x20
    80002b42:	cfa58593          	addi	a1,a1,-774 # 80022838 <sb>
    80002b46:	8526                	mv	a0,s1
    80002b48:	62a000ef          	jal	80003172 <initlog>
  ireclaim(dev);
    80002b4c:	8526                	mv	a0,s1
    80002b4e:	ee3ff0ef          	jal	80002a30 <ireclaim>
}
    80002b52:	70a2                	ld	ra,40(sp)
    80002b54:	7402                	ld	s0,32(sp)
    80002b56:	64e2                	ld	s1,24(sp)
    80002b58:	6942                	ld	s2,16(sp)
    80002b5a:	69a2                	ld	s3,8(sp)
    80002b5c:	6145                	addi	sp,sp,48
    80002b5e:	8082                	ret
    panic("invalid file system");
    80002b60:	00005517          	auipc	a0,0x5
    80002b64:	8c850513          	addi	a0,a0,-1848 # 80007428 <etext+0x428>
    80002b68:	7e7020ef          	jal	80005b4e <panic>

0000000080002b6c <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    80002b6c:	1141                	addi	sp,sp,-16
    80002b6e:	e422                	sd	s0,8(sp)
    80002b70:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80002b72:	411c                	lw	a5,0(a0)
    80002b74:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    80002b76:	415c                	lw	a5,4(a0)
    80002b78:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    80002b7a:	04451783          	lh	a5,68(a0)
    80002b7e:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80002b82:	04a51783          	lh	a5,74(a0)
    80002b86:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    80002b8a:	04c56783          	lwu	a5,76(a0)
    80002b8e:	e99c                	sd	a5,16(a1)
}
    80002b90:	6422                	ld	s0,8(sp)
    80002b92:	0141                	addi	sp,sp,16
    80002b94:	8082                	ret

0000000080002b96 <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80002b96:	457c                	lw	a5,76(a0)
    80002b98:	0ed7eb63          	bltu	a5,a3,80002c8e <readi+0xf8>
{
    80002b9c:	7159                	addi	sp,sp,-112
    80002b9e:	f486                	sd	ra,104(sp)
    80002ba0:	f0a2                	sd	s0,96(sp)
    80002ba2:	eca6                	sd	s1,88(sp)
    80002ba4:	e0d2                	sd	s4,64(sp)
    80002ba6:	fc56                	sd	s5,56(sp)
    80002ba8:	f85a                	sd	s6,48(sp)
    80002baa:	f45e                	sd	s7,40(sp)
    80002bac:	1880                	addi	s0,sp,112
    80002bae:	8b2a                	mv	s6,a0
    80002bb0:	8bae                	mv	s7,a1
    80002bb2:	8a32                	mv	s4,a2
    80002bb4:	84b6                	mv	s1,a3
    80002bb6:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    80002bb8:	9f35                	addw	a4,a4,a3
    return 0;
    80002bba:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80002bbc:	0cd76063          	bltu	a4,a3,80002c7c <readi+0xe6>
    80002bc0:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80002bc2:	00e7f463          	bgeu	a5,a4,80002bca <readi+0x34>
    n = ip->size - off;
    80002bc6:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002bca:	080a8f63          	beqz	s5,80002c68 <readi+0xd2>
    80002bce:	e8ca                	sd	s2,80(sp)
    80002bd0:	f062                	sd	s8,32(sp)
    80002bd2:	ec66                	sd	s9,24(sp)
    80002bd4:	e86a                	sd	s10,16(sp)
    80002bd6:	e46e                	sd	s11,8(sp)
    80002bd8:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80002bda:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80002bde:	5c7d                	li	s8,-1
    80002be0:	a80d                	j	80002c12 <readi+0x7c>
    80002be2:	020d1d93          	slli	s11,s10,0x20
    80002be6:	020ddd93          	srli	s11,s11,0x20
    80002bea:	05890613          	addi	a2,s2,88
    80002bee:	86ee                	mv	a3,s11
    80002bf0:	963a                	add	a2,a2,a4
    80002bf2:	85d2                	mv	a1,s4
    80002bf4:	855e                	mv	a0,s7
    80002bf6:	c73fe0ef          	jal	80001868 <either_copyout>
    80002bfa:	05850763          	beq	a0,s8,80002c48 <readi+0xb2>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    80002bfe:	854a                	mv	a0,s2
    80002c00:	e42ff0ef          	jal	80002242 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002c04:	013d09bb          	addw	s3,s10,s3
    80002c08:	009d04bb          	addw	s1,s10,s1
    80002c0c:	9a6e                	add	s4,s4,s11
    80002c0e:	0559f763          	bgeu	s3,s5,80002c5c <readi+0xc6>
    uint addr = bmap(ip, off/BSIZE);
    80002c12:	00a4d59b          	srliw	a1,s1,0xa
    80002c16:	855a                	mv	a0,s6
    80002c18:	8a7ff0ef          	jal	800024be <bmap>
    80002c1c:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80002c20:	c5b1                	beqz	a1,80002c6c <readi+0xd6>
    bp = bread(ip->dev, addr);
    80002c22:	000b2503          	lw	a0,0(s6)
    80002c26:	d14ff0ef          	jal	8000213a <bread>
    80002c2a:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80002c2c:	3ff4f713          	andi	a4,s1,1023
    80002c30:	40ec87bb          	subw	a5,s9,a4
    80002c34:	413a86bb          	subw	a3,s5,s3
    80002c38:	8d3e                	mv	s10,a5
    80002c3a:	2781                	sext.w	a5,a5
    80002c3c:	0006861b          	sext.w	a2,a3
    80002c40:	faf671e3          	bgeu	a2,a5,80002be2 <readi+0x4c>
    80002c44:	8d36                	mv	s10,a3
    80002c46:	bf71                	j	80002be2 <readi+0x4c>
      brelse(bp);
    80002c48:	854a                	mv	a0,s2
    80002c4a:	df8ff0ef          	jal	80002242 <brelse>
      tot = -1;
    80002c4e:	59fd                	li	s3,-1
      break;
    80002c50:	6946                	ld	s2,80(sp)
    80002c52:	7c02                	ld	s8,32(sp)
    80002c54:	6ce2                	ld	s9,24(sp)
    80002c56:	6d42                	ld	s10,16(sp)
    80002c58:	6da2                	ld	s11,8(sp)
    80002c5a:	a831                	j	80002c76 <readi+0xe0>
    80002c5c:	6946                	ld	s2,80(sp)
    80002c5e:	7c02                	ld	s8,32(sp)
    80002c60:	6ce2                	ld	s9,24(sp)
    80002c62:	6d42                	ld	s10,16(sp)
    80002c64:	6da2                	ld	s11,8(sp)
    80002c66:	a801                	j	80002c76 <readi+0xe0>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80002c68:	89d6                	mv	s3,s5
    80002c6a:	a031                	j	80002c76 <readi+0xe0>
    80002c6c:	6946                	ld	s2,80(sp)
    80002c6e:	7c02                	ld	s8,32(sp)
    80002c70:	6ce2                	ld	s9,24(sp)
    80002c72:	6d42                	ld	s10,16(sp)
    80002c74:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80002c76:	0009851b          	sext.w	a0,s3
    80002c7a:	69a6                	ld	s3,72(sp)
}
    80002c7c:	70a6                	ld	ra,104(sp)
    80002c7e:	7406                	ld	s0,96(sp)
    80002c80:	64e6                	ld	s1,88(sp)
    80002c82:	6a06                	ld	s4,64(sp)
    80002c84:	7ae2                	ld	s5,56(sp)
    80002c86:	7b42                	ld	s6,48(sp)
    80002c88:	7ba2                	ld	s7,40(sp)
    80002c8a:	6165                	addi	sp,sp,112
    80002c8c:	8082                	ret
    return 0;
    80002c8e:	4501                	li	a0,0
}
    80002c90:	8082                	ret

0000000080002c92 <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    80002c92:	457c                	lw	a5,76(a0)
    80002c94:	10d7e063          	bltu	a5,a3,80002d94 <writei+0x102>
{
    80002c98:	7159                	addi	sp,sp,-112
    80002c9a:	f486                	sd	ra,104(sp)
    80002c9c:	f0a2                	sd	s0,96(sp)
    80002c9e:	e8ca                	sd	s2,80(sp)
    80002ca0:	e0d2                	sd	s4,64(sp)
    80002ca2:	fc56                	sd	s5,56(sp)
    80002ca4:	f85a                	sd	s6,48(sp)
    80002ca6:	f45e                	sd	s7,40(sp)
    80002ca8:	1880                	addi	s0,sp,112
    80002caa:	8aaa                	mv	s5,a0
    80002cac:	8bae                	mv	s7,a1
    80002cae:	8a32                	mv	s4,a2
    80002cb0:	8936                	mv	s2,a3
    80002cb2:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80002cb4:	00e687bb          	addw	a5,a3,a4
    80002cb8:	0ed7e063          	bltu	a5,a3,80002d98 <writei+0x106>
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80002cbc:	00043737          	lui	a4,0x43
    80002cc0:	0cf76e63          	bltu	a4,a5,80002d9c <writei+0x10a>
    80002cc4:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002cc6:	0a0b0f63          	beqz	s6,80002d84 <writei+0xf2>
    80002cca:	eca6                	sd	s1,88(sp)
    80002ccc:	f062                	sd	s8,32(sp)
    80002cce:	ec66                	sd	s9,24(sp)
    80002cd0:	e86a                	sd	s10,16(sp)
    80002cd2:	e46e                	sd	s11,8(sp)
    80002cd4:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80002cd6:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80002cda:	5c7d                	li	s8,-1
    80002cdc:	a825                	j	80002d14 <writei+0x82>
    80002cde:	020d1d93          	slli	s11,s10,0x20
    80002ce2:	020ddd93          	srli	s11,s11,0x20
    80002ce6:	05848513          	addi	a0,s1,88
    80002cea:	86ee                	mv	a3,s11
    80002cec:	8652                	mv	a2,s4
    80002cee:	85de                	mv	a1,s7
    80002cf0:	953a                	add	a0,a0,a4
    80002cf2:	bc1fe0ef          	jal	800018b2 <either_copyin>
    80002cf6:	05850a63          	beq	a0,s8,80002d4a <writei+0xb8>
      brelse(bp);
      break;
    }
    log_write(bp);
    80002cfa:	8526                	mv	a0,s1
    80002cfc:	678000ef          	jal	80003374 <log_write>
    brelse(bp);
    80002d00:	8526                	mv	a0,s1
    80002d02:	d40ff0ef          	jal	80002242 <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002d06:	013d09bb          	addw	s3,s10,s3
    80002d0a:	012d093b          	addw	s2,s10,s2
    80002d0e:	9a6e                	add	s4,s4,s11
    80002d10:	0569f063          	bgeu	s3,s6,80002d50 <writei+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    80002d14:	00a9559b          	srliw	a1,s2,0xa
    80002d18:	8556                	mv	a0,s5
    80002d1a:	fa4ff0ef          	jal	800024be <bmap>
    80002d1e:	0005059b          	sext.w	a1,a0
    if(addr == 0)
    80002d22:	c59d                	beqz	a1,80002d50 <writei+0xbe>
    bp = bread(ip->dev, addr);
    80002d24:	000aa503          	lw	a0,0(s5)
    80002d28:	c12ff0ef          	jal	8000213a <bread>
    80002d2c:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    80002d2e:	3ff97713          	andi	a4,s2,1023
    80002d32:	40ec87bb          	subw	a5,s9,a4
    80002d36:	413b06bb          	subw	a3,s6,s3
    80002d3a:	8d3e                	mv	s10,a5
    80002d3c:	2781                	sext.w	a5,a5
    80002d3e:	0006861b          	sext.w	a2,a3
    80002d42:	f8f67ee3          	bgeu	a2,a5,80002cde <writei+0x4c>
    80002d46:	8d36                	mv	s10,a3
    80002d48:	bf59                	j	80002cde <writei+0x4c>
      brelse(bp);
    80002d4a:	8526                	mv	a0,s1
    80002d4c:	cf6ff0ef          	jal	80002242 <brelse>
  }

  if(off > ip->size)
    80002d50:	04caa783          	lw	a5,76(s5)
    80002d54:	0327fa63          	bgeu	a5,s2,80002d88 <writei+0xf6>
    ip->size = off;
    80002d58:	052aa623          	sw	s2,76(s5)
    80002d5c:	64e6                	ld	s1,88(sp)
    80002d5e:	7c02                	ld	s8,32(sp)
    80002d60:	6ce2                	ld	s9,24(sp)
    80002d62:	6d42                	ld	s10,16(sp)
    80002d64:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    80002d66:	8556                	mv	a0,s5
    80002d68:	9ebff0ef          	jal	80002752 <iupdate>

  return tot;
    80002d6c:	0009851b          	sext.w	a0,s3
    80002d70:	69a6                	ld	s3,72(sp)
}
    80002d72:	70a6                	ld	ra,104(sp)
    80002d74:	7406                	ld	s0,96(sp)
    80002d76:	6946                	ld	s2,80(sp)
    80002d78:	6a06                	ld	s4,64(sp)
    80002d7a:	7ae2                	ld	s5,56(sp)
    80002d7c:	7b42                	ld	s6,48(sp)
    80002d7e:	7ba2                	ld	s7,40(sp)
    80002d80:	6165                	addi	sp,sp,112
    80002d82:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80002d84:	89da                	mv	s3,s6
    80002d86:	b7c5                	j	80002d66 <writei+0xd4>
    80002d88:	64e6                	ld	s1,88(sp)
    80002d8a:	7c02                	ld	s8,32(sp)
    80002d8c:	6ce2                	ld	s9,24(sp)
    80002d8e:	6d42                	ld	s10,16(sp)
    80002d90:	6da2                	ld	s11,8(sp)
    80002d92:	bfd1                	j	80002d66 <writei+0xd4>
    return -1;
    80002d94:	557d                	li	a0,-1
}
    80002d96:	8082                	ret
    return -1;
    80002d98:	557d                	li	a0,-1
    80002d9a:	bfe1                	j	80002d72 <writei+0xe0>
    return -1;
    80002d9c:	557d                	li	a0,-1
    80002d9e:	bfd1                	j	80002d72 <writei+0xe0>

0000000080002da0 <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    80002da0:	1141                	addi	sp,sp,-16
    80002da2:	e406                	sd	ra,8(sp)
    80002da4:	e022                	sd	s0,0(sp)
    80002da6:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80002da8:	4639                	li	a2,14
    80002daa:	c70fd0ef          	jal	8000021a <strncmp>
}
    80002dae:	60a2                	ld	ra,8(sp)
    80002db0:	6402                	ld	s0,0(sp)
    80002db2:	0141                	addi	sp,sp,16
    80002db4:	8082                	ret

0000000080002db6 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80002db6:	7139                	addi	sp,sp,-64
    80002db8:	fc06                	sd	ra,56(sp)
    80002dba:	f822                	sd	s0,48(sp)
    80002dbc:	f426                	sd	s1,40(sp)
    80002dbe:	f04a                	sd	s2,32(sp)
    80002dc0:	ec4e                	sd	s3,24(sp)
    80002dc2:	e852                	sd	s4,16(sp)
    80002dc4:	0080                	addi	s0,sp,64
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    80002dc6:	04451703          	lh	a4,68(a0)
    80002dca:	4785                	li	a5,1
    80002dcc:	00f71a63          	bne	a4,a5,80002de0 <dirlookup+0x2a>
    80002dd0:	892a                	mv	s2,a0
    80002dd2:	89ae                	mv	s3,a1
    80002dd4:	8a32                	mv	s4,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    80002dd6:	457c                	lw	a5,76(a0)
    80002dd8:	4481                	li	s1,0
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80002dda:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002ddc:	e39d                	bnez	a5,80002e02 <dirlookup+0x4c>
    80002dde:	a095                	j	80002e42 <dirlookup+0x8c>
    panic("dirlookup not DIR");
    80002de0:	00004517          	auipc	a0,0x4
    80002de4:	66050513          	addi	a0,a0,1632 # 80007440 <etext+0x440>
    80002de8:	567020ef          	jal	80005b4e <panic>
      panic("dirlookup read");
    80002dec:	00004517          	auipc	a0,0x4
    80002df0:	66c50513          	addi	a0,a0,1644 # 80007458 <etext+0x458>
    80002df4:	55b020ef          	jal	80005b4e <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002df8:	24c1                	addiw	s1,s1,16
    80002dfa:	04c92783          	lw	a5,76(s2)
    80002dfe:	04f4f163          	bgeu	s1,a5,80002e40 <dirlookup+0x8a>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002e02:	4741                	li	a4,16
    80002e04:	86a6                	mv	a3,s1
    80002e06:	fc040613          	addi	a2,s0,-64
    80002e0a:	4581                	li	a1,0
    80002e0c:	854a                	mv	a0,s2
    80002e0e:	d89ff0ef          	jal	80002b96 <readi>
    80002e12:	47c1                	li	a5,16
    80002e14:	fcf51ce3          	bne	a0,a5,80002dec <dirlookup+0x36>
    if(de.inum == 0)
    80002e18:	fc045783          	lhu	a5,-64(s0)
    80002e1c:	dff1                	beqz	a5,80002df8 <dirlookup+0x42>
    if(namecmp(name, de.name) == 0){
    80002e1e:	fc240593          	addi	a1,s0,-62
    80002e22:	854e                	mv	a0,s3
    80002e24:	f7dff0ef          	jal	80002da0 <namecmp>
    80002e28:	f961                	bnez	a0,80002df8 <dirlookup+0x42>
      if(poff)
    80002e2a:	000a0463          	beqz	s4,80002e32 <dirlookup+0x7c>
        *poff = off;
    80002e2e:	009a2023          	sw	s1,0(s4)
      return iget(dp->dev, inum);
    80002e32:	fc045583          	lhu	a1,-64(s0)
    80002e36:	00092503          	lw	a0,0(s2)
    80002e3a:	f58ff0ef          	jal	80002592 <iget>
    80002e3e:	a011                	j	80002e42 <dirlookup+0x8c>
  return 0;
    80002e40:	4501                	li	a0,0
}
    80002e42:	70e2                	ld	ra,56(sp)
    80002e44:	7442                	ld	s0,48(sp)
    80002e46:	74a2                	ld	s1,40(sp)
    80002e48:	7902                	ld	s2,32(sp)
    80002e4a:	69e2                	ld	s3,24(sp)
    80002e4c:	6a42                	ld	s4,16(sp)
    80002e4e:	6121                	addi	sp,sp,64
    80002e50:	8082                	ret

0000000080002e52 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    80002e52:	711d                	addi	sp,sp,-96
    80002e54:	ec86                	sd	ra,88(sp)
    80002e56:	e8a2                	sd	s0,80(sp)
    80002e58:	e4a6                	sd	s1,72(sp)
    80002e5a:	e0ca                	sd	s2,64(sp)
    80002e5c:	fc4e                	sd	s3,56(sp)
    80002e5e:	f852                	sd	s4,48(sp)
    80002e60:	f456                	sd	s5,40(sp)
    80002e62:	f05a                	sd	s6,32(sp)
    80002e64:	ec5e                	sd	s7,24(sp)
    80002e66:	e862                	sd	s8,16(sp)
    80002e68:	e466                	sd	s9,8(sp)
    80002e6a:	1080                	addi	s0,sp,96
    80002e6c:	84aa                	mv	s1,a0
    80002e6e:	8b2e                	mv	s6,a1
    80002e70:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80002e72:	00054703          	lbu	a4,0(a0)
    80002e76:	02f00793          	li	a5,47
    80002e7a:	00f70e63          	beq	a4,a5,80002e96 <namex+0x44>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80002e7e:	80efe0ef          	jal	80000e8c <myproc>
    80002e82:	15053503          	ld	a0,336(a0)
    80002e86:	94bff0ef          	jal	800027d0 <idup>
    80002e8a:	8a2a                	mv	s4,a0
  while(*path == '/')
    80002e8c:	02f00913          	li	s2,47
  if(len >= DIRSIZ)
    80002e90:	4c35                	li	s8,13

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80002e92:	4b85                	li	s7,1
    80002e94:	a871                	j	80002f30 <namex+0xde>
    ip = iget(ROOTDEV, ROOTINO);
    80002e96:	4585                	li	a1,1
    80002e98:	4505                	li	a0,1
    80002e9a:	ef8ff0ef          	jal	80002592 <iget>
    80002e9e:	8a2a                	mv	s4,a0
    80002ea0:	b7f5                	j	80002e8c <namex+0x3a>
      iunlockput(ip);
    80002ea2:	8552                	mv	a0,s4
    80002ea4:	b6dff0ef          	jal	80002a10 <iunlockput>
      return 0;
    80002ea8:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80002eaa:	8552                	mv	a0,s4
    80002eac:	60e6                	ld	ra,88(sp)
    80002eae:	6446                	ld	s0,80(sp)
    80002eb0:	64a6                	ld	s1,72(sp)
    80002eb2:	6906                	ld	s2,64(sp)
    80002eb4:	79e2                	ld	s3,56(sp)
    80002eb6:	7a42                	ld	s4,48(sp)
    80002eb8:	7aa2                	ld	s5,40(sp)
    80002eba:	7b02                	ld	s6,32(sp)
    80002ebc:	6be2                	ld	s7,24(sp)
    80002ebe:	6c42                	ld	s8,16(sp)
    80002ec0:	6ca2                	ld	s9,8(sp)
    80002ec2:	6125                	addi	sp,sp,96
    80002ec4:	8082                	ret
      iunlock(ip);
    80002ec6:	8552                	mv	a0,s4
    80002ec8:	9edff0ef          	jal	800028b4 <iunlock>
      return ip;
    80002ecc:	bff9                	j	80002eaa <namex+0x58>
      iunlockput(ip);
    80002ece:	8552                	mv	a0,s4
    80002ed0:	b41ff0ef          	jal	80002a10 <iunlockput>
      return 0;
    80002ed4:	8a4e                	mv	s4,s3
    80002ed6:	bfd1                	j	80002eaa <namex+0x58>
  len = path - s;
    80002ed8:	40998633          	sub	a2,s3,s1
    80002edc:	00060c9b          	sext.w	s9,a2
  if(len >= DIRSIZ)
    80002ee0:	099c5063          	bge	s8,s9,80002f60 <namex+0x10e>
    memmove(name, s, DIRSIZ);
    80002ee4:	4639                	li	a2,14
    80002ee6:	85a6                	mv	a1,s1
    80002ee8:	8556                	mv	a0,s5
    80002eea:	ac0fd0ef          	jal	800001aa <memmove>
    80002eee:	84ce                	mv	s1,s3
  while(*path == '/')
    80002ef0:	0004c783          	lbu	a5,0(s1)
    80002ef4:	01279763          	bne	a5,s2,80002f02 <namex+0xb0>
    path++;
    80002ef8:	0485                	addi	s1,s1,1
  while(*path == '/')
    80002efa:	0004c783          	lbu	a5,0(s1)
    80002efe:	ff278de3          	beq	a5,s2,80002ef8 <namex+0xa6>
    ilock(ip);
    80002f02:	8552                	mv	a0,s4
    80002f04:	903ff0ef          	jal	80002806 <ilock>
    if(ip->type != T_DIR){
    80002f08:	044a1783          	lh	a5,68(s4)
    80002f0c:	f9779be3          	bne	a5,s7,80002ea2 <namex+0x50>
    if(nameiparent && *path == '\0'){
    80002f10:	000b0563          	beqz	s6,80002f1a <namex+0xc8>
    80002f14:	0004c783          	lbu	a5,0(s1)
    80002f18:	d7dd                	beqz	a5,80002ec6 <namex+0x74>
    if((next = dirlookup(ip, name, 0)) == 0){
    80002f1a:	4601                	li	a2,0
    80002f1c:	85d6                	mv	a1,s5
    80002f1e:	8552                	mv	a0,s4
    80002f20:	e97ff0ef          	jal	80002db6 <dirlookup>
    80002f24:	89aa                	mv	s3,a0
    80002f26:	d545                	beqz	a0,80002ece <namex+0x7c>
    iunlockput(ip);
    80002f28:	8552                	mv	a0,s4
    80002f2a:	ae7ff0ef          	jal	80002a10 <iunlockput>
    ip = next;
    80002f2e:	8a4e                	mv	s4,s3
  while(*path == '/')
    80002f30:	0004c783          	lbu	a5,0(s1)
    80002f34:	01279763          	bne	a5,s2,80002f42 <namex+0xf0>
    path++;
    80002f38:	0485                	addi	s1,s1,1
  while(*path == '/')
    80002f3a:	0004c783          	lbu	a5,0(s1)
    80002f3e:	ff278de3          	beq	a5,s2,80002f38 <namex+0xe6>
  if(*path == 0)
    80002f42:	cb8d                	beqz	a5,80002f74 <namex+0x122>
  while(*path != '/' && *path != 0)
    80002f44:	0004c783          	lbu	a5,0(s1)
    80002f48:	89a6                	mv	s3,s1
  len = path - s;
    80002f4a:	4c81                	li	s9,0
    80002f4c:	4601                	li	a2,0
  while(*path != '/' && *path != 0)
    80002f4e:	01278963          	beq	a5,s2,80002f60 <namex+0x10e>
    80002f52:	d3d9                	beqz	a5,80002ed8 <namex+0x86>
    path++;
    80002f54:	0985                	addi	s3,s3,1
  while(*path != '/' && *path != 0)
    80002f56:	0009c783          	lbu	a5,0(s3)
    80002f5a:	ff279ce3          	bne	a5,s2,80002f52 <namex+0x100>
    80002f5e:	bfad                	j	80002ed8 <namex+0x86>
    memmove(name, s, len);
    80002f60:	2601                	sext.w	a2,a2
    80002f62:	85a6                	mv	a1,s1
    80002f64:	8556                	mv	a0,s5
    80002f66:	a44fd0ef          	jal	800001aa <memmove>
    name[len] = 0;
    80002f6a:	9cd6                	add	s9,s9,s5
    80002f6c:	000c8023          	sb	zero,0(s9) # 2000 <_entry-0x7fffe000>
    80002f70:	84ce                	mv	s1,s3
    80002f72:	bfbd                	j	80002ef0 <namex+0x9e>
  if(nameiparent){
    80002f74:	f20b0be3          	beqz	s6,80002eaa <namex+0x58>
    iput(ip);
    80002f78:	8552                	mv	a0,s4
    80002f7a:	a0fff0ef          	jal	80002988 <iput>
    return 0;
    80002f7e:	4a01                	li	s4,0
    80002f80:	b72d                	j	80002eaa <namex+0x58>

0000000080002f82 <dirlink>:
{
    80002f82:	7139                	addi	sp,sp,-64
    80002f84:	fc06                	sd	ra,56(sp)
    80002f86:	f822                	sd	s0,48(sp)
    80002f88:	f04a                	sd	s2,32(sp)
    80002f8a:	ec4e                	sd	s3,24(sp)
    80002f8c:	e852                	sd	s4,16(sp)
    80002f8e:	0080                	addi	s0,sp,64
    80002f90:	892a                	mv	s2,a0
    80002f92:	8a2e                	mv	s4,a1
    80002f94:	89b2                	mv	s3,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80002f96:	4601                	li	a2,0
    80002f98:	e1fff0ef          	jal	80002db6 <dirlookup>
    80002f9c:	e535                	bnez	a0,80003008 <dirlink+0x86>
    80002f9e:	f426                	sd	s1,40(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002fa0:	04c92483          	lw	s1,76(s2)
    80002fa4:	c48d                	beqz	s1,80002fce <dirlink+0x4c>
    80002fa6:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002fa8:	4741                	li	a4,16
    80002faa:	86a6                	mv	a3,s1
    80002fac:	fc040613          	addi	a2,s0,-64
    80002fb0:	4581                	li	a1,0
    80002fb2:	854a                	mv	a0,s2
    80002fb4:	be3ff0ef          	jal	80002b96 <readi>
    80002fb8:	47c1                	li	a5,16
    80002fba:	04f51b63          	bne	a0,a5,80003010 <dirlink+0x8e>
    if(de.inum == 0)
    80002fbe:	fc045783          	lhu	a5,-64(s0)
    80002fc2:	c791                	beqz	a5,80002fce <dirlink+0x4c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80002fc4:	24c1                	addiw	s1,s1,16
    80002fc6:	04c92783          	lw	a5,76(s2)
    80002fca:	fcf4efe3          	bltu	s1,a5,80002fa8 <dirlink+0x26>
  strncpy(de.name, name, DIRSIZ);
    80002fce:	4639                	li	a2,14
    80002fd0:	85d2                	mv	a1,s4
    80002fd2:	fc240513          	addi	a0,s0,-62
    80002fd6:	a7afd0ef          	jal	80000250 <strncpy>
  de.inum = inum;
    80002fda:	fd341023          	sh	s3,-64(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80002fde:	4741                	li	a4,16
    80002fe0:	86a6                	mv	a3,s1
    80002fe2:	fc040613          	addi	a2,s0,-64
    80002fe6:	4581                	li	a1,0
    80002fe8:	854a                	mv	a0,s2
    80002fea:	ca9ff0ef          	jal	80002c92 <writei>
    80002fee:	1541                	addi	a0,a0,-16
    80002ff0:	00a03533          	snez	a0,a0
    80002ff4:	40a00533          	neg	a0,a0
    80002ff8:	74a2                	ld	s1,40(sp)
}
    80002ffa:	70e2                	ld	ra,56(sp)
    80002ffc:	7442                	ld	s0,48(sp)
    80002ffe:	7902                	ld	s2,32(sp)
    80003000:	69e2                	ld	s3,24(sp)
    80003002:	6a42                	ld	s4,16(sp)
    80003004:	6121                	addi	sp,sp,64
    80003006:	8082                	ret
    iput(ip);
    80003008:	981ff0ef          	jal	80002988 <iput>
    return -1;
    8000300c:	557d                	li	a0,-1
    8000300e:	b7f5                	j	80002ffa <dirlink+0x78>
      panic("dirlink read");
    80003010:	00004517          	auipc	a0,0x4
    80003014:	45850513          	addi	a0,a0,1112 # 80007468 <etext+0x468>
    80003018:	337020ef          	jal	80005b4e <panic>

000000008000301c <namei>:

struct inode*
namei(char *path)
{
    8000301c:	1101                	addi	sp,sp,-32
    8000301e:	ec06                	sd	ra,24(sp)
    80003020:	e822                	sd	s0,16(sp)
    80003022:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003024:	fe040613          	addi	a2,s0,-32
    80003028:	4581                	li	a1,0
    8000302a:	e29ff0ef          	jal	80002e52 <namex>
}
    8000302e:	60e2                	ld	ra,24(sp)
    80003030:	6442                	ld	s0,16(sp)
    80003032:	6105                	addi	sp,sp,32
    80003034:	8082                	ret

0000000080003036 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003036:	1141                	addi	sp,sp,-16
    80003038:	e406                	sd	ra,8(sp)
    8000303a:	e022                	sd	s0,0(sp)
    8000303c:	0800                	addi	s0,sp,16
    8000303e:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003040:	4585                	li	a1,1
    80003042:	e11ff0ef          	jal	80002e52 <namex>
}
    80003046:	60a2                	ld	ra,8(sp)
    80003048:	6402                	ld	s0,0(sp)
    8000304a:	0141                	addi	sp,sp,16
    8000304c:	8082                	ret

000000008000304e <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    8000304e:	1101                	addi	sp,sp,-32
    80003050:	ec06                	sd	ra,24(sp)
    80003052:	e822                	sd	s0,16(sp)
    80003054:	e426                	sd	s1,8(sp)
    80003056:	e04a                	sd	s2,0(sp)
    80003058:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    8000305a:	00021917          	auipc	s2,0x21
    8000305e:	2a690913          	addi	s2,s2,678 # 80024300 <log>
    80003062:	01892583          	lw	a1,24(s2)
    80003066:	02492503          	lw	a0,36(s2)
    8000306a:	8d0ff0ef          	jal	8000213a <bread>
    8000306e:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003070:	02892603          	lw	a2,40(s2)
    80003074:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003076:	00c05f63          	blez	a2,80003094 <write_head+0x46>
    8000307a:	00021717          	auipc	a4,0x21
    8000307e:	2b270713          	addi	a4,a4,690 # 8002432c <log+0x2c>
    80003082:	87aa                	mv	a5,a0
    80003084:	060a                	slli	a2,a2,0x2
    80003086:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003088:	4314                	lw	a3,0(a4)
    8000308a:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    8000308c:	0711                	addi	a4,a4,4
    8000308e:	0791                	addi	a5,a5,4
    80003090:	fec79ce3          	bne	a5,a2,80003088 <write_head+0x3a>
  }
  bwrite(buf);
    80003094:	8526                	mv	a0,s1
    80003096:	97aff0ef          	jal	80002210 <bwrite>
  brelse(buf);
    8000309a:	8526                	mv	a0,s1
    8000309c:	9a6ff0ef          	jal	80002242 <brelse>
}
    800030a0:	60e2                	ld	ra,24(sp)
    800030a2:	6442                	ld	s0,16(sp)
    800030a4:	64a2                	ld	s1,8(sp)
    800030a6:	6902                	ld	s2,0(sp)
    800030a8:	6105                	addi	sp,sp,32
    800030aa:	8082                	ret

00000000800030ac <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    800030ac:	00021797          	auipc	a5,0x21
    800030b0:	27c7a783          	lw	a5,636(a5) # 80024328 <log+0x28>
    800030b4:	0af05e63          	blez	a5,80003170 <install_trans+0xc4>
{
    800030b8:	715d                	addi	sp,sp,-80
    800030ba:	e486                	sd	ra,72(sp)
    800030bc:	e0a2                	sd	s0,64(sp)
    800030be:	fc26                	sd	s1,56(sp)
    800030c0:	f84a                	sd	s2,48(sp)
    800030c2:	f44e                	sd	s3,40(sp)
    800030c4:	f052                	sd	s4,32(sp)
    800030c6:	ec56                	sd	s5,24(sp)
    800030c8:	e85a                	sd	s6,16(sp)
    800030ca:	e45e                	sd	s7,8(sp)
    800030cc:	0880                	addi	s0,sp,80
    800030ce:	8b2a                	mv	s6,a0
    800030d0:	00021a97          	auipc	s5,0x21
    800030d4:	25ca8a93          	addi	s5,s5,604 # 8002432c <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    800030d8:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800030da:	00004b97          	auipc	s7,0x4
    800030de:	39eb8b93          	addi	s7,s7,926 # 80007478 <etext+0x478>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    800030e2:	00021a17          	auipc	s4,0x21
    800030e6:	21ea0a13          	addi	s4,s4,542 # 80024300 <log>
    800030ea:	a025                	j	80003112 <install_trans+0x66>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    800030ec:	000aa603          	lw	a2,0(s5)
    800030f0:	85ce                	mv	a1,s3
    800030f2:	855e                	mv	a0,s7
    800030f4:	774020ef          	jal	80005868 <printf>
    800030f8:	a839                	j	80003116 <install_trans+0x6a>
    brelse(lbuf);
    800030fa:	854a                	mv	a0,s2
    800030fc:	946ff0ef          	jal	80002242 <brelse>
    brelse(dbuf);
    80003100:	8526                	mv	a0,s1
    80003102:	940ff0ef          	jal	80002242 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003106:	2985                	addiw	s3,s3,1
    80003108:	0a91                	addi	s5,s5,4
    8000310a:	028a2783          	lw	a5,40(s4)
    8000310e:	04f9d663          	bge	s3,a5,8000315a <install_trans+0xae>
    if(recovering) {
    80003112:	fc0b1de3          	bnez	s6,800030ec <install_trans+0x40>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003116:	018a2583          	lw	a1,24(s4)
    8000311a:	013585bb          	addw	a1,a1,s3
    8000311e:	2585                	addiw	a1,a1,1
    80003120:	024a2503          	lw	a0,36(s4)
    80003124:	816ff0ef          	jal	8000213a <bread>
    80003128:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    8000312a:	000aa583          	lw	a1,0(s5)
    8000312e:	024a2503          	lw	a0,36(s4)
    80003132:	808ff0ef          	jal	8000213a <bread>
    80003136:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003138:	40000613          	li	a2,1024
    8000313c:	05890593          	addi	a1,s2,88
    80003140:	05850513          	addi	a0,a0,88
    80003144:	866fd0ef          	jal	800001aa <memmove>
    bwrite(dbuf);  // write dst to disk
    80003148:	8526                	mv	a0,s1
    8000314a:	8c6ff0ef          	jal	80002210 <bwrite>
    if(recovering == 0)
    8000314e:	fa0b16e3          	bnez	s6,800030fa <install_trans+0x4e>
      bunpin(dbuf);
    80003152:	8526                	mv	a0,s1
    80003154:	9aaff0ef          	jal	800022fe <bunpin>
    80003158:	b74d                	j	800030fa <install_trans+0x4e>
}
    8000315a:	60a6                	ld	ra,72(sp)
    8000315c:	6406                	ld	s0,64(sp)
    8000315e:	74e2                	ld	s1,56(sp)
    80003160:	7942                	ld	s2,48(sp)
    80003162:	79a2                	ld	s3,40(sp)
    80003164:	7a02                	ld	s4,32(sp)
    80003166:	6ae2                	ld	s5,24(sp)
    80003168:	6b42                	ld	s6,16(sp)
    8000316a:	6ba2                	ld	s7,8(sp)
    8000316c:	6161                	addi	sp,sp,80
    8000316e:	8082                	ret
    80003170:	8082                	ret

0000000080003172 <initlog>:
{
    80003172:	7179                	addi	sp,sp,-48
    80003174:	f406                	sd	ra,40(sp)
    80003176:	f022                	sd	s0,32(sp)
    80003178:	ec26                	sd	s1,24(sp)
    8000317a:	e84a                	sd	s2,16(sp)
    8000317c:	e44e                	sd	s3,8(sp)
    8000317e:	1800                	addi	s0,sp,48
    80003180:	892a                	mv	s2,a0
    80003182:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003184:	00021497          	auipc	s1,0x21
    80003188:	17c48493          	addi	s1,s1,380 # 80024300 <log>
    8000318c:	00004597          	auipc	a1,0x4
    80003190:	30c58593          	addi	a1,a1,780 # 80007498 <etext+0x498>
    80003194:	8526                	mv	a0,s1
    80003196:	3f5020ef          	jal	80005d8a <initlock>
  log.start = sb->logstart;
    8000319a:	0149a583          	lw	a1,20(s3)
    8000319e:	cc8c                	sw	a1,24(s1)
  log.dev = dev;
    800031a0:	0324a223          	sw	s2,36(s1)
  struct buf *buf = bread(log.dev, log.start);
    800031a4:	854a                	mv	a0,s2
    800031a6:	f95fe0ef          	jal	8000213a <bread>
  log.lh.n = lh->n;
    800031aa:	4d30                	lw	a2,88(a0)
    800031ac:	d490                	sw	a2,40(s1)
  for (i = 0; i < log.lh.n; i++) {
    800031ae:	00c05f63          	blez	a2,800031cc <initlog+0x5a>
    800031b2:	87aa                	mv	a5,a0
    800031b4:	00021717          	auipc	a4,0x21
    800031b8:	17870713          	addi	a4,a4,376 # 8002432c <log+0x2c>
    800031bc:	060a                	slli	a2,a2,0x2
    800031be:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    800031c0:	4ff4                	lw	a3,92(a5)
    800031c2:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    800031c4:	0791                	addi	a5,a5,4
    800031c6:	0711                	addi	a4,a4,4
    800031c8:	fec79ce3          	bne	a5,a2,800031c0 <initlog+0x4e>
  brelse(buf);
    800031cc:	876ff0ef          	jal	80002242 <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    800031d0:	4505                	li	a0,1
    800031d2:	edbff0ef          	jal	800030ac <install_trans>
  log.lh.n = 0;
    800031d6:	00021797          	auipc	a5,0x21
    800031da:	1407a923          	sw	zero,338(a5) # 80024328 <log+0x28>
  write_head(); // clear the log
    800031de:	e71ff0ef          	jal	8000304e <write_head>
}
    800031e2:	70a2                	ld	ra,40(sp)
    800031e4:	7402                	ld	s0,32(sp)
    800031e6:	64e2                	ld	s1,24(sp)
    800031e8:	6942                	ld	s2,16(sp)
    800031ea:	69a2                	ld	s3,8(sp)
    800031ec:	6145                	addi	sp,sp,48
    800031ee:	8082                	ret

00000000800031f0 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    800031f0:	1101                	addi	sp,sp,-32
    800031f2:	ec06                	sd	ra,24(sp)
    800031f4:	e822                	sd	s0,16(sp)
    800031f6:	e426                	sd	s1,8(sp)
    800031f8:	e04a                	sd	s2,0(sp)
    800031fa:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    800031fc:	00021517          	auipc	a0,0x21
    80003200:	10450513          	addi	a0,a0,260 # 80024300 <log>
    80003204:	407020ef          	jal	80005e0a <acquire>
  while(1){
    if(log.committing){
    80003208:	00021497          	auipc	s1,0x21
    8000320c:	0f848493          	addi	s1,s1,248 # 80024300 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003210:	4979                	li	s2,30
    80003212:	a029                	j	8000321c <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003214:	85a6                	mv	a1,s1
    80003216:	8526                	mv	a0,s1
    80003218:	ae8fe0ef          	jal	80001500 <sleep>
    if(log.committing){
    8000321c:	509c                	lw	a5,32(s1)
    8000321e:	fbfd                	bnez	a5,80003214 <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003220:	4cd8                	lw	a4,28(s1)
    80003222:	2705                	addiw	a4,a4,1
    80003224:	0027179b          	slliw	a5,a4,0x2
    80003228:	9fb9                	addw	a5,a5,a4
    8000322a:	0017979b          	slliw	a5,a5,0x1
    8000322e:	5494                	lw	a3,40(s1)
    80003230:	9fb5                	addw	a5,a5,a3
    80003232:	00f95763          	bge	s2,a5,80003240 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003236:	85a6                	mv	a1,s1
    80003238:	8526                	mv	a0,s1
    8000323a:	ac6fe0ef          	jal	80001500 <sleep>
    8000323e:	bff9                	j	8000321c <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003240:	00021517          	auipc	a0,0x21
    80003244:	0c050513          	addi	a0,a0,192 # 80024300 <log>
    80003248:	cd58                	sw	a4,28(a0)
      release(&log.lock);
    8000324a:	459020ef          	jal	80005ea2 <release>
      break;
    }
  }
}
    8000324e:	60e2                	ld	ra,24(sp)
    80003250:	6442                	ld	s0,16(sp)
    80003252:	64a2                	ld	s1,8(sp)
    80003254:	6902                	ld	s2,0(sp)
    80003256:	6105                	addi	sp,sp,32
    80003258:	8082                	ret

000000008000325a <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    8000325a:	7139                	addi	sp,sp,-64
    8000325c:	fc06                	sd	ra,56(sp)
    8000325e:	f822                	sd	s0,48(sp)
    80003260:	f426                	sd	s1,40(sp)
    80003262:	f04a                	sd	s2,32(sp)
    80003264:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003266:	00021497          	auipc	s1,0x21
    8000326a:	09a48493          	addi	s1,s1,154 # 80024300 <log>
    8000326e:	8526                	mv	a0,s1
    80003270:	39b020ef          	jal	80005e0a <acquire>
  log.outstanding -= 1;
    80003274:	4cdc                	lw	a5,28(s1)
    80003276:	37fd                	addiw	a5,a5,-1
    80003278:	0007891b          	sext.w	s2,a5
    8000327c:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    8000327e:	509c                	lw	a5,32(s1)
    80003280:	ef9d                	bnez	a5,800032be <end_op+0x64>
    panic("log.committing");
  if(log.outstanding == 0){
    80003282:	04091763          	bnez	s2,800032d0 <end_op+0x76>
    do_commit = 1;
    log.committing = 1;
    80003286:	00021497          	auipc	s1,0x21
    8000328a:	07a48493          	addi	s1,s1,122 # 80024300 <log>
    8000328e:	4785                	li	a5,1
    80003290:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003292:	8526                	mv	a0,s1
    80003294:	40f020ef          	jal	80005ea2 <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003298:	549c                	lw	a5,40(s1)
    8000329a:	04f04b63          	bgtz	a5,800032f0 <end_op+0x96>
    acquire(&log.lock);
    8000329e:	00021497          	auipc	s1,0x21
    800032a2:	06248493          	addi	s1,s1,98 # 80024300 <log>
    800032a6:	8526                	mv	a0,s1
    800032a8:	363020ef          	jal	80005e0a <acquire>
    log.committing = 0;
    800032ac:	0204a023          	sw	zero,32(s1)
    wakeup(&log);
    800032b0:	8526                	mv	a0,s1
    800032b2:	a9afe0ef          	jal	8000154c <wakeup>
    release(&log.lock);
    800032b6:	8526                	mv	a0,s1
    800032b8:	3eb020ef          	jal	80005ea2 <release>
}
    800032bc:	a025                	j	800032e4 <end_op+0x8a>
    800032be:	ec4e                	sd	s3,24(sp)
    800032c0:	e852                	sd	s4,16(sp)
    800032c2:	e456                	sd	s5,8(sp)
    panic("log.committing");
    800032c4:	00004517          	auipc	a0,0x4
    800032c8:	1dc50513          	addi	a0,a0,476 # 800074a0 <etext+0x4a0>
    800032cc:	083020ef          	jal	80005b4e <panic>
    wakeup(&log);
    800032d0:	00021497          	auipc	s1,0x21
    800032d4:	03048493          	addi	s1,s1,48 # 80024300 <log>
    800032d8:	8526                	mv	a0,s1
    800032da:	a72fe0ef          	jal	8000154c <wakeup>
  release(&log.lock);
    800032de:	8526                	mv	a0,s1
    800032e0:	3c3020ef          	jal	80005ea2 <release>
}
    800032e4:	70e2                	ld	ra,56(sp)
    800032e6:	7442                	ld	s0,48(sp)
    800032e8:	74a2                	ld	s1,40(sp)
    800032ea:	7902                	ld	s2,32(sp)
    800032ec:	6121                	addi	sp,sp,64
    800032ee:	8082                	ret
    800032f0:	ec4e                	sd	s3,24(sp)
    800032f2:	e852                	sd	s4,16(sp)
    800032f4:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    800032f6:	00021a97          	auipc	s5,0x21
    800032fa:	036a8a93          	addi	s5,s5,54 # 8002432c <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    800032fe:	00021a17          	auipc	s4,0x21
    80003302:	002a0a13          	addi	s4,s4,2 # 80024300 <log>
    80003306:	018a2583          	lw	a1,24(s4)
    8000330a:	012585bb          	addw	a1,a1,s2
    8000330e:	2585                	addiw	a1,a1,1
    80003310:	024a2503          	lw	a0,36(s4)
    80003314:	e27fe0ef          	jal	8000213a <bread>
    80003318:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    8000331a:	000aa583          	lw	a1,0(s5)
    8000331e:	024a2503          	lw	a0,36(s4)
    80003322:	e19fe0ef          	jal	8000213a <bread>
    80003326:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003328:	40000613          	li	a2,1024
    8000332c:	05850593          	addi	a1,a0,88
    80003330:	05848513          	addi	a0,s1,88
    80003334:	e77fc0ef          	jal	800001aa <memmove>
    bwrite(to);  // write the log
    80003338:	8526                	mv	a0,s1
    8000333a:	ed7fe0ef          	jal	80002210 <bwrite>
    brelse(from);
    8000333e:	854e                	mv	a0,s3
    80003340:	f03fe0ef          	jal	80002242 <brelse>
    brelse(to);
    80003344:	8526                	mv	a0,s1
    80003346:	efdfe0ef          	jal	80002242 <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    8000334a:	2905                	addiw	s2,s2,1
    8000334c:	0a91                	addi	s5,s5,4
    8000334e:	028a2783          	lw	a5,40(s4)
    80003352:	faf94ae3          	blt	s2,a5,80003306 <end_op+0xac>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003356:	cf9ff0ef          	jal	8000304e <write_head>
    install_trans(0); // Now install writes to home locations
    8000335a:	4501                	li	a0,0
    8000335c:	d51ff0ef          	jal	800030ac <install_trans>
    log.lh.n = 0;
    80003360:	00021797          	auipc	a5,0x21
    80003364:	fc07a423          	sw	zero,-56(a5) # 80024328 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003368:	ce7ff0ef          	jal	8000304e <write_head>
    8000336c:	69e2                	ld	s3,24(sp)
    8000336e:	6a42                	ld	s4,16(sp)
    80003370:	6aa2                	ld	s5,8(sp)
    80003372:	b735                	j	8000329e <end_op+0x44>

0000000080003374 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003374:	1101                	addi	sp,sp,-32
    80003376:	ec06                	sd	ra,24(sp)
    80003378:	e822                	sd	s0,16(sp)
    8000337a:	e426                	sd	s1,8(sp)
    8000337c:	e04a                	sd	s2,0(sp)
    8000337e:	1000                	addi	s0,sp,32
    80003380:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003382:	00021917          	auipc	s2,0x21
    80003386:	f7e90913          	addi	s2,s2,-130 # 80024300 <log>
    8000338a:	854a                	mv	a0,s2
    8000338c:	27f020ef          	jal	80005e0a <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003390:	02892603          	lw	a2,40(s2)
    80003394:	47f5                	li	a5,29
    80003396:	04c7cc63          	blt	a5,a2,800033ee <log_write+0x7a>
    panic("too big a transaction");
  if (log.outstanding < 1)
    8000339a:	00021797          	auipc	a5,0x21
    8000339e:	f827a783          	lw	a5,-126(a5) # 8002431c <log+0x1c>
    800033a2:	04f05c63          	blez	a5,800033fa <log_write+0x86>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    800033a6:	4781                	li	a5,0
    800033a8:	04c05f63          	blez	a2,80003406 <log_write+0x92>
    if (log.lh.block[i] == b->blockno)   // log absorption
    800033ac:	44cc                	lw	a1,12(s1)
    800033ae:	00021717          	auipc	a4,0x21
    800033b2:	f7e70713          	addi	a4,a4,-130 # 8002432c <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    800033b6:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    800033b8:	4314                	lw	a3,0(a4)
    800033ba:	04b68663          	beq	a3,a1,80003406 <log_write+0x92>
  for (i = 0; i < log.lh.n; i++) {
    800033be:	2785                	addiw	a5,a5,1
    800033c0:	0711                	addi	a4,a4,4
    800033c2:	fef61be3          	bne	a2,a5,800033b8 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    800033c6:	0621                	addi	a2,a2,8
    800033c8:	060a                	slli	a2,a2,0x2
    800033ca:	00021797          	auipc	a5,0x21
    800033ce:	f3678793          	addi	a5,a5,-202 # 80024300 <log>
    800033d2:	97b2                	add	a5,a5,a2
    800033d4:	44d8                	lw	a4,12(s1)
    800033d6:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    800033d8:	8526                	mv	a0,s1
    800033da:	ef1fe0ef          	jal	800022ca <bpin>
    log.lh.n++;
    800033de:	00021717          	auipc	a4,0x21
    800033e2:	f2270713          	addi	a4,a4,-222 # 80024300 <log>
    800033e6:	571c                	lw	a5,40(a4)
    800033e8:	2785                	addiw	a5,a5,1
    800033ea:	d71c                	sw	a5,40(a4)
    800033ec:	a80d                	j	8000341e <log_write+0xaa>
    panic("too big a transaction");
    800033ee:	00004517          	auipc	a0,0x4
    800033f2:	0c250513          	addi	a0,a0,194 # 800074b0 <etext+0x4b0>
    800033f6:	758020ef          	jal	80005b4e <panic>
    panic("log_write outside of trans");
    800033fa:	00004517          	auipc	a0,0x4
    800033fe:	0ce50513          	addi	a0,a0,206 # 800074c8 <etext+0x4c8>
    80003402:	74c020ef          	jal	80005b4e <panic>
  log.lh.block[i] = b->blockno;
    80003406:	00878693          	addi	a3,a5,8
    8000340a:	068a                	slli	a3,a3,0x2
    8000340c:	00021717          	auipc	a4,0x21
    80003410:	ef470713          	addi	a4,a4,-268 # 80024300 <log>
    80003414:	9736                	add	a4,a4,a3
    80003416:	44d4                	lw	a3,12(s1)
    80003418:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    8000341a:	faf60fe3          	beq	a2,a5,800033d8 <log_write+0x64>
  }
  release(&log.lock);
    8000341e:	00021517          	auipc	a0,0x21
    80003422:	ee250513          	addi	a0,a0,-286 # 80024300 <log>
    80003426:	27d020ef          	jal	80005ea2 <release>
}
    8000342a:	60e2                	ld	ra,24(sp)
    8000342c:	6442                	ld	s0,16(sp)
    8000342e:	64a2                	ld	s1,8(sp)
    80003430:	6902                	ld	s2,0(sp)
    80003432:	6105                	addi	sp,sp,32
    80003434:	8082                	ret

0000000080003436 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80003436:	1101                	addi	sp,sp,-32
    80003438:	ec06                	sd	ra,24(sp)
    8000343a:	e822                	sd	s0,16(sp)
    8000343c:	e426                	sd	s1,8(sp)
    8000343e:	e04a                	sd	s2,0(sp)
    80003440:	1000                	addi	s0,sp,32
    80003442:	84aa                	mv	s1,a0
    80003444:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80003446:	00004597          	auipc	a1,0x4
    8000344a:	0a258593          	addi	a1,a1,162 # 800074e8 <etext+0x4e8>
    8000344e:	0521                	addi	a0,a0,8
    80003450:	13b020ef          	jal	80005d8a <initlock>
  lk->name = name;
    80003454:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80003458:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000345c:	0204a423          	sw	zero,40(s1)
}
    80003460:	60e2                	ld	ra,24(sp)
    80003462:	6442                	ld	s0,16(sp)
    80003464:	64a2                	ld	s1,8(sp)
    80003466:	6902                	ld	s2,0(sp)
    80003468:	6105                	addi	sp,sp,32
    8000346a:	8082                	ret

000000008000346c <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000346c:	1101                	addi	sp,sp,-32
    8000346e:	ec06                	sd	ra,24(sp)
    80003470:	e822                	sd	s0,16(sp)
    80003472:	e426                	sd	s1,8(sp)
    80003474:	e04a                	sd	s2,0(sp)
    80003476:	1000                	addi	s0,sp,32
    80003478:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000347a:	00850913          	addi	s2,a0,8
    8000347e:	854a                	mv	a0,s2
    80003480:	18b020ef          	jal	80005e0a <acquire>
  while (lk->locked) {
    80003484:	409c                	lw	a5,0(s1)
    80003486:	c799                	beqz	a5,80003494 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80003488:	85ca                	mv	a1,s2
    8000348a:	8526                	mv	a0,s1
    8000348c:	874fe0ef          	jal	80001500 <sleep>
  while (lk->locked) {
    80003490:	409c                	lw	a5,0(s1)
    80003492:	fbfd                	bnez	a5,80003488 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80003494:	4785                	li	a5,1
    80003496:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80003498:	9f5fd0ef          	jal	80000e8c <myproc>
    8000349c:	591c                	lw	a5,48(a0)
    8000349e:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    800034a0:	854a                	mv	a0,s2
    800034a2:	201020ef          	jal	80005ea2 <release>
}
    800034a6:	60e2                	ld	ra,24(sp)
    800034a8:	6442                	ld	s0,16(sp)
    800034aa:	64a2                	ld	s1,8(sp)
    800034ac:	6902                	ld	s2,0(sp)
    800034ae:	6105                	addi	sp,sp,32
    800034b0:	8082                	ret

00000000800034b2 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    800034b2:	1101                	addi	sp,sp,-32
    800034b4:	ec06                	sd	ra,24(sp)
    800034b6:	e822                	sd	s0,16(sp)
    800034b8:	e426                	sd	s1,8(sp)
    800034ba:	e04a                	sd	s2,0(sp)
    800034bc:	1000                	addi	s0,sp,32
    800034be:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    800034c0:	00850913          	addi	s2,a0,8
    800034c4:	854a                	mv	a0,s2
    800034c6:	145020ef          	jal	80005e0a <acquire>
  lk->locked = 0;
    800034ca:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800034ce:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800034d2:	8526                	mv	a0,s1
    800034d4:	878fe0ef          	jal	8000154c <wakeup>
  release(&lk->lk);
    800034d8:	854a                	mv	a0,s2
    800034da:	1c9020ef          	jal	80005ea2 <release>
}
    800034de:	60e2                	ld	ra,24(sp)
    800034e0:	6442                	ld	s0,16(sp)
    800034e2:	64a2                	ld	s1,8(sp)
    800034e4:	6902                	ld	s2,0(sp)
    800034e6:	6105                	addi	sp,sp,32
    800034e8:	8082                	ret

00000000800034ea <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800034ea:	7179                	addi	sp,sp,-48
    800034ec:	f406                	sd	ra,40(sp)
    800034ee:	f022                	sd	s0,32(sp)
    800034f0:	ec26                	sd	s1,24(sp)
    800034f2:	e84a                	sd	s2,16(sp)
    800034f4:	1800                	addi	s0,sp,48
    800034f6:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800034f8:	00850913          	addi	s2,a0,8
    800034fc:	854a                	mv	a0,s2
    800034fe:	10d020ef          	jal	80005e0a <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    80003502:	409c                	lw	a5,0(s1)
    80003504:	ef81                	bnez	a5,8000351c <holdingsleep+0x32>
    80003506:	4481                	li	s1,0
  release(&lk->lk);
    80003508:	854a                	mv	a0,s2
    8000350a:	199020ef          	jal	80005ea2 <release>
  return r;
}
    8000350e:	8526                	mv	a0,s1
    80003510:	70a2                	ld	ra,40(sp)
    80003512:	7402                	ld	s0,32(sp)
    80003514:	64e2                	ld	s1,24(sp)
    80003516:	6942                	ld	s2,16(sp)
    80003518:	6145                	addi	sp,sp,48
    8000351a:	8082                	ret
    8000351c:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    8000351e:	0284a983          	lw	s3,40(s1)
    80003522:	96bfd0ef          	jal	80000e8c <myproc>
    80003526:	5904                	lw	s1,48(a0)
    80003528:	413484b3          	sub	s1,s1,s3
    8000352c:	0014b493          	seqz	s1,s1
    80003530:	69a2                	ld	s3,8(sp)
    80003532:	bfd9                	j	80003508 <holdingsleep+0x1e>

0000000080003534 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80003534:	1141                	addi	sp,sp,-16
    80003536:	e406                	sd	ra,8(sp)
    80003538:	e022                	sd	s0,0(sp)
    8000353a:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000353c:	00004597          	auipc	a1,0x4
    80003540:	fbc58593          	addi	a1,a1,-68 # 800074f8 <etext+0x4f8>
    80003544:	00021517          	auipc	a0,0x21
    80003548:	f0450513          	addi	a0,a0,-252 # 80024448 <ftable>
    8000354c:	03f020ef          	jal	80005d8a <initlock>
}
    80003550:	60a2                	ld	ra,8(sp)
    80003552:	6402                	ld	s0,0(sp)
    80003554:	0141                	addi	sp,sp,16
    80003556:	8082                	ret

0000000080003558 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80003558:	1101                	addi	sp,sp,-32
    8000355a:	ec06                	sd	ra,24(sp)
    8000355c:	e822                	sd	s0,16(sp)
    8000355e:	e426                	sd	s1,8(sp)
    80003560:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80003562:	00021517          	auipc	a0,0x21
    80003566:	ee650513          	addi	a0,a0,-282 # 80024448 <ftable>
    8000356a:	0a1020ef          	jal	80005e0a <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000356e:	00021497          	auipc	s1,0x21
    80003572:	ef248493          	addi	s1,s1,-270 # 80024460 <ftable+0x18>
    80003576:	00022717          	auipc	a4,0x22
    8000357a:	e8a70713          	addi	a4,a4,-374 # 80025400 <disk>
    if(f->ref == 0){
    8000357e:	40dc                	lw	a5,4(s1)
    80003580:	cf89                	beqz	a5,8000359a <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80003582:	02848493          	addi	s1,s1,40
    80003586:	fee49ce3          	bne	s1,a4,8000357e <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    8000358a:	00021517          	auipc	a0,0x21
    8000358e:	ebe50513          	addi	a0,a0,-322 # 80024448 <ftable>
    80003592:	111020ef          	jal	80005ea2 <release>
  return 0;
    80003596:	4481                	li	s1,0
    80003598:	a809                	j	800035aa <filealloc+0x52>
      f->ref = 1;
    8000359a:	4785                	li	a5,1
    8000359c:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000359e:	00021517          	auipc	a0,0x21
    800035a2:	eaa50513          	addi	a0,a0,-342 # 80024448 <ftable>
    800035a6:	0fd020ef          	jal	80005ea2 <release>
}
    800035aa:	8526                	mv	a0,s1
    800035ac:	60e2                	ld	ra,24(sp)
    800035ae:	6442                	ld	s0,16(sp)
    800035b0:	64a2                	ld	s1,8(sp)
    800035b2:	6105                	addi	sp,sp,32
    800035b4:	8082                	ret

00000000800035b6 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    800035b6:	1101                	addi	sp,sp,-32
    800035b8:	ec06                	sd	ra,24(sp)
    800035ba:	e822                	sd	s0,16(sp)
    800035bc:	e426                	sd	s1,8(sp)
    800035be:	1000                	addi	s0,sp,32
    800035c0:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800035c2:	00021517          	auipc	a0,0x21
    800035c6:	e8650513          	addi	a0,a0,-378 # 80024448 <ftable>
    800035ca:	041020ef          	jal	80005e0a <acquire>
  if(f->ref < 1)
    800035ce:	40dc                	lw	a5,4(s1)
    800035d0:	02f05063          	blez	a5,800035f0 <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800035d4:	2785                	addiw	a5,a5,1
    800035d6:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800035d8:	00021517          	auipc	a0,0x21
    800035dc:	e7050513          	addi	a0,a0,-400 # 80024448 <ftable>
    800035e0:	0c3020ef          	jal	80005ea2 <release>
  return f;
}
    800035e4:	8526                	mv	a0,s1
    800035e6:	60e2                	ld	ra,24(sp)
    800035e8:	6442                	ld	s0,16(sp)
    800035ea:	64a2                	ld	s1,8(sp)
    800035ec:	6105                	addi	sp,sp,32
    800035ee:	8082                	ret
    panic("filedup");
    800035f0:	00004517          	auipc	a0,0x4
    800035f4:	f1050513          	addi	a0,a0,-240 # 80007500 <etext+0x500>
    800035f8:	556020ef          	jal	80005b4e <panic>

00000000800035fc <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800035fc:	7139                	addi	sp,sp,-64
    800035fe:	fc06                	sd	ra,56(sp)
    80003600:	f822                	sd	s0,48(sp)
    80003602:	f426                	sd	s1,40(sp)
    80003604:	0080                	addi	s0,sp,64
    80003606:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    80003608:	00021517          	auipc	a0,0x21
    8000360c:	e4050513          	addi	a0,a0,-448 # 80024448 <ftable>
    80003610:	7fa020ef          	jal	80005e0a <acquire>
  if(f->ref < 1)
    80003614:	40dc                	lw	a5,4(s1)
    80003616:	04f05a63          	blez	a5,8000366a <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    8000361a:	37fd                	addiw	a5,a5,-1
    8000361c:	0007871b          	sext.w	a4,a5
    80003620:	c0dc                	sw	a5,4(s1)
    80003622:	04e04e63          	bgtz	a4,8000367e <fileclose+0x82>
    80003626:	f04a                	sd	s2,32(sp)
    80003628:	ec4e                	sd	s3,24(sp)
    8000362a:	e852                	sd	s4,16(sp)
    8000362c:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    8000362e:	0004a903          	lw	s2,0(s1)
    80003632:	0094ca83          	lbu	s5,9(s1)
    80003636:	0104ba03          	ld	s4,16(s1)
    8000363a:	0184b983          	ld	s3,24(s1)
  f->ref = 0;
    8000363e:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    80003642:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80003646:	00021517          	auipc	a0,0x21
    8000364a:	e0250513          	addi	a0,a0,-510 # 80024448 <ftable>
    8000364e:	055020ef          	jal	80005ea2 <release>

  if(ff.type == FD_PIPE){
    80003652:	4785                	li	a5,1
    80003654:	04f90063          	beq	s2,a5,80003694 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80003658:	3979                	addiw	s2,s2,-2
    8000365a:	4785                	li	a5,1
    8000365c:	0527f563          	bgeu	a5,s2,800036a6 <fileclose+0xaa>
    80003660:	7902                	ld	s2,32(sp)
    80003662:	69e2                	ld	s3,24(sp)
    80003664:	6a42                	ld	s4,16(sp)
    80003666:	6aa2                	ld	s5,8(sp)
    80003668:	a00d                	j	8000368a <fileclose+0x8e>
    8000366a:	f04a                	sd	s2,32(sp)
    8000366c:	ec4e                	sd	s3,24(sp)
    8000366e:	e852                	sd	s4,16(sp)
    80003670:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80003672:	00004517          	auipc	a0,0x4
    80003676:	e9650513          	addi	a0,a0,-362 # 80007508 <etext+0x508>
    8000367a:	4d4020ef          	jal	80005b4e <panic>
    release(&ftable.lock);
    8000367e:	00021517          	auipc	a0,0x21
    80003682:	dca50513          	addi	a0,a0,-566 # 80024448 <ftable>
    80003686:	01d020ef          	jal	80005ea2 <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    8000368a:	70e2                	ld	ra,56(sp)
    8000368c:	7442                	ld	s0,48(sp)
    8000368e:	74a2                	ld	s1,40(sp)
    80003690:	6121                	addi	sp,sp,64
    80003692:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80003694:	85d6                	mv	a1,s5
    80003696:	8552                	mv	a0,s4
    80003698:	336000ef          	jal	800039ce <pipeclose>
    8000369c:	7902                	ld	s2,32(sp)
    8000369e:	69e2                	ld	s3,24(sp)
    800036a0:	6a42                	ld	s4,16(sp)
    800036a2:	6aa2                	ld	s5,8(sp)
    800036a4:	b7dd                	j	8000368a <fileclose+0x8e>
    begin_op();
    800036a6:	b4bff0ef          	jal	800031f0 <begin_op>
    iput(ff.ip);
    800036aa:	854e                	mv	a0,s3
    800036ac:	adcff0ef          	jal	80002988 <iput>
    end_op();
    800036b0:	babff0ef          	jal	8000325a <end_op>
    800036b4:	7902                	ld	s2,32(sp)
    800036b6:	69e2                	ld	s3,24(sp)
    800036b8:	6a42                	ld	s4,16(sp)
    800036ba:	6aa2                	ld	s5,8(sp)
    800036bc:	b7f9                	j	8000368a <fileclose+0x8e>

00000000800036be <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    800036be:	715d                	addi	sp,sp,-80
    800036c0:	e486                	sd	ra,72(sp)
    800036c2:	e0a2                	sd	s0,64(sp)
    800036c4:	fc26                	sd	s1,56(sp)
    800036c6:	f44e                	sd	s3,40(sp)
    800036c8:	0880                	addi	s0,sp,80
    800036ca:	84aa                	mv	s1,a0
    800036cc:	89ae                	mv	s3,a1
  struct proc *p = myproc();
    800036ce:	fbefd0ef          	jal	80000e8c <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800036d2:	409c                	lw	a5,0(s1)
    800036d4:	37f9                	addiw	a5,a5,-2
    800036d6:	4705                	li	a4,1
    800036d8:	04f76063          	bltu	a4,a5,80003718 <filestat+0x5a>
    800036dc:	f84a                	sd	s2,48(sp)
    800036de:	892a                	mv	s2,a0
    ilock(f->ip);
    800036e0:	6c88                	ld	a0,24(s1)
    800036e2:	924ff0ef          	jal	80002806 <ilock>
    stati(f->ip, &st);
    800036e6:	fb840593          	addi	a1,s0,-72
    800036ea:	6c88                	ld	a0,24(s1)
    800036ec:	c80ff0ef          	jal	80002b6c <stati>
    iunlock(f->ip);
    800036f0:	6c88                	ld	a0,24(s1)
    800036f2:	9c2ff0ef          	jal	800028b4 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800036f6:	46e1                	li	a3,24
    800036f8:	fb840613          	addi	a2,s0,-72
    800036fc:	85ce                	mv	a1,s3
    800036fe:	05093503          	ld	a0,80(s2)
    80003702:	ca6fd0ef          	jal	80000ba8 <copyout>
    80003706:	41f5551b          	sraiw	a0,a0,0x1f
    8000370a:	7942                	ld	s2,48(sp)
      return -1;
    return 0;
  }
  return -1;
}
    8000370c:	60a6                	ld	ra,72(sp)
    8000370e:	6406                	ld	s0,64(sp)
    80003710:	74e2                	ld	s1,56(sp)
    80003712:	79a2                	ld	s3,40(sp)
    80003714:	6161                	addi	sp,sp,80
    80003716:	8082                	ret
  return -1;
    80003718:	557d                	li	a0,-1
    8000371a:	bfcd                	j	8000370c <filestat+0x4e>

000000008000371c <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    8000371c:	7179                	addi	sp,sp,-48
    8000371e:	f406                	sd	ra,40(sp)
    80003720:	f022                	sd	s0,32(sp)
    80003722:	e84a                	sd	s2,16(sp)
    80003724:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80003726:	00854783          	lbu	a5,8(a0)
    8000372a:	cfd1                	beqz	a5,800037c6 <fileread+0xaa>
    8000372c:	ec26                	sd	s1,24(sp)
    8000372e:	e44e                	sd	s3,8(sp)
    80003730:	84aa                	mv	s1,a0
    80003732:	89ae                	mv	s3,a1
    80003734:	8932                	mv	s2,a2
    return -1;

  if(f->type == FD_PIPE){
    80003736:	411c                	lw	a5,0(a0)
    80003738:	4705                	li	a4,1
    8000373a:	04e78363          	beq	a5,a4,80003780 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    8000373e:	470d                	li	a4,3
    80003740:	04e78763          	beq	a5,a4,8000378e <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80003744:	4709                	li	a4,2
    80003746:	06e79a63          	bne	a5,a4,800037ba <fileread+0x9e>
    ilock(f->ip);
    8000374a:	6d08                	ld	a0,24(a0)
    8000374c:	8baff0ef          	jal	80002806 <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80003750:	874a                	mv	a4,s2
    80003752:	5094                	lw	a3,32(s1)
    80003754:	864e                	mv	a2,s3
    80003756:	4585                	li	a1,1
    80003758:	6c88                	ld	a0,24(s1)
    8000375a:	c3cff0ef          	jal	80002b96 <readi>
    8000375e:	892a                	mv	s2,a0
    80003760:	00a05563          	blez	a0,8000376a <fileread+0x4e>
      f->off += r;
    80003764:	509c                	lw	a5,32(s1)
    80003766:	9fa9                	addw	a5,a5,a0
    80003768:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000376a:	6c88                	ld	a0,24(s1)
    8000376c:	948ff0ef          	jal	800028b4 <iunlock>
    80003770:	64e2                	ld	s1,24(sp)
    80003772:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80003774:	854a                	mv	a0,s2
    80003776:	70a2                	ld	ra,40(sp)
    80003778:	7402                	ld	s0,32(sp)
    8000377a:	6942                	ld	s2,16(sp)
    8000377c:	6145                	addi	sp,sp,48
    8000377e:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80003780:	6908                	ld	a0,16(a0)
    80003782:	388000ef          	jal	80003b0a <piperead>
    80003786:	892a                	mv	s2,a0
    80003788:	64e2                	ld	s1,24(sp)
    8000378a:	69a2                	ld	s3,8(sp)
    8000378c:	b7e5                	j	80003774 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    8000378e:	02451783          	lh	a5,36(a0)
    80003792:	03079693          	slli	a3,a5,0x30
    80003796:	92c1                	srli	a3,a3,0x30
    80003798:	4725                	li	a4,9
    8000379a:	02d76863          	bltu	a4,a3,800037ca <fileread+0xae>
    8000379e:	0792                	slli	a5,a5,0x4
    800037a0:	00021717          	auipc	a4,0x21
    800037a4:	c0870713          	addi	a4,a4,-1016 # 800243a8 <devsw>
    800037a8:	97ba                	add	a5,a5,a4
    800037aa:	639c                	ld	a5,0(a5)
    800037ac:	c39d                	beqz	a5,800037d2 <fileread+0xb6>
    r = devsw[f->major].read(1, addr, n);
    800037ae:	4505                	li	a0,1
    800037b0:	9782                	jalr	a5
    800037b2:	892a                	mv	s2,a0
    800037b4:	64e2                	ld	s1,24(sp)
    800037b6:	69a2                	ld	s3,8(sp)
    800037b8:	bf75                	j	80003774 <fileread+0x58>
    panic("fileread");
    800037ba:	00004517          	auipc	a0,0x4
    800037be:	d5e50513          	addi	a0,a0,-674 # 80007518 <etext+0x518>
    800037c2:	38c020ef          	jal	80005b4e <panic>
    return -1;
    800037c6:	597d                	li	s2,-1
    800037c8:	b775                	j	80003774 <fileread+0x58>
      return -1;
    800037ca:	597d                	li	s2,-1
    800037cc:	64e2                	ld	s1,24(sp)
    800037ce:	69a2                	ld	s3,8(sp)
    800037d0:	b755                	j	80003774 <fileread+0x58>
    800037d2:	597d                	li	s2,-1
    800037d4:	64e2                	ld	s1,24(sp)
    800037d6:	69a2                	ld	s3,8(sp)
    800037d8:	bf71                	j	80003774 <fileread+0x58>

00000000800037da <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800037da:	00954783          	lbu	a5,9(a0)
    800037de:	10078b63          	beqz	a5,800038f4 <filewrite+0x11a>
{
    800037e2:	715d                	addi	sp,sp,-80
    800037e4:	e486                	sd	ra,72(sp)
    800037e6:	e0a2                	sd	s0,64(sp)
    800037e8:	f84a                	sd	s2,48(sp)
    800037ea:	f052                	sd	s4,32(sp)
    800037ec:	e85a                	sd	s6,16(sp)
    800037ee:	0880                	addi	s0,sp,80
    800037f0:	892a                	mv	s2,a0
    800037f2:	8b2e                	mv	s6,a1
    800037f4:	8a32                	mv	s4,a2
    return -1;

  if(f->type == FD_PIPE){
    800037f6:	411c                	lw	a5,0(a0)
    800037f8:	4705                	li	a4,1
    800037fa:	02e78763          	beq	a5,a4,80003828 <filewrite+0x4e>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800037fe:	470d                	li	a4,3
    80003800:	02e78863          	beq	a5,a4,80003830 <filewrite+0x56>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    80003804:	4709                	li	a4,2
    80003806:	0ce79c63          	bne	a5,a4,800038de <filewrite+0x104>
    8000380a:	f44e                	sd	s3,40(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    8000380c:	0ac05863          	blez	a2,800038bc <filewrite+0xe2>
    80003810:	fc26                	sd	s1,56(sp)
    80003812:	ec56                	sd	s5,24(sp)
    80003814:	e45e                	sd	s7,8(sp)
    80003816:	e062                	sd	s8,0(sp)
    int i = 0;
    80003818:	4981                	li	s3,0
      int n1 = n - i;
      if(n1 > max)
    8000381a:	6b85                	lui	s7,0x1
    8000381c:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    80003820:	6c05                	lui	s8,0x1
    80003822:	c00c0c1b          	addiw	s8,s8,-1024 # c00 <_entry-0x7ffff400>
    80003826:	a8b5                	j	800038a2 <filewrite+0xc8>
    ret = pipewrite(f->pipe, addr, n);
    80003828:	6908                	ld	a0,16(a0)
    8000382a:	1fc000ef          	jal	80003a26 <pipewrite>
    8000382e:	a04d                	j	800038d0 <filewrite+0xf6>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    80003830:	02451783          	lh	a5,36(a0)
    80003834:	03079693          	slli	a3,a5,0x30
    80003838:	92c1                	srli	a3,a3,0x30
    8000383a:	4725                	li	a4,9
    8000383c:	0ad76e63          	bltu	a4,a3,800038f8 <filewrite+0x11e>
    80003840:	0792                	slli	a5,a5,0x4
    80003842:	00021717          	auipc	a4,0x21
    80003846:	b6670713          	addi	a4,a4,-1178 # 800243a8 <devsw>
    8000384a:	97ba                	add	a5,a5,a4
    8000384c:	679c                	ld	a5,8(a5)
    8000384e:	c7dd                	beqz	a5,800038fc <filewrite+0x122>
    ret = devsw[f->major].write(1, addr, n);
    80003850:	4505                	li	a0,1
    80003852:	9782                	jalr	a5
    80003854:	a8b5                	j	800038d0 <filewrite+0xf6>
      if(n1 > max)
    80003856:	00048a9b          	sext.w	s5,s1
        n1 = max;

      begin_op();
    8000385a:	997ff0ef          	jal	800031f0 <begin_op>
      ilock(f->ip);
    8000385e:	01893503          	ld	a0,24(s2)
    80003862:	fa5fe0ef          	jal	80002806 <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80003866:	8756                	mv	a4,s5
    80003868:	02092683          	lw	a3,32(s2)
    8000386c:	01698633          	add	a2,s3,s6
    80003870:	4585                	li	a1,1
    80003872:	01893503          	ld	a0,24(s2)
    80003876:	c1cff0ef          	jal	80002c92 <writei>
    8000387a:	84aa                	mv	s1,a0
    8000387c:	00a05763          	blez	a0,8000388a <filewrite+0xb0>
        f->off += r;
    80003880:	02092783          	lw	a5,32(s2)
    80003884:	9fa9                	addw	a5,a5,a0
    80003886:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    8000388a:	01893503          	ld	a0,24(s2)
    8000388e:	826ff0ef          	jal	800028b4 <iunlock>
      end_op();
    80003892:	9c9ff0ef          	jal	8000325a <end_op>

      if(r != n1){
    80003896:	029a9563          	bne	s5,s1,800038c0 <filewrite+0xe6>
        // error from writei
        break;
      }
      i += r;
    8000389a:	013489bb          	addw	s3,s1,s3
    while(i < n){
    8000389e:	0149da63          	bge	s3,s4,800038b2 <filewrite+0xd8>
      int n1 = n - i;
    800038a2:	413a04bb          	subw	s1,s4,s3
      if(n1 > max)
    800038a6:	0004879b          	sext.w	a5,s1
    800038aa:	fafbd6e3          	bge	s7,a5,80003856 <filewrite+0x7c>
    800038ae:	84e2                	mv	s1,s8
    800038b0:	b75d                	j	80003856 <filewrite+0x7c>
    800038b2:	74e2                	ld	s1,56(sp)
    800038b4:	6ae2                	ld	s5,24(sp)
    800038b6:	6ba2                	ld	s7,8(sp)
    800038b8:	6c02                	ld	s8,0(sp)
    800038ba:	a039                	j	800038c8 <filewrite+0xee>
    int i = 0;
    800038bc:	4981                	li	s3,0
    800038be:	a029                	j	800038c8 <filewrite+0xee>
    800038c0:	74e2                	ld	s1,56(sp)
    800038c2:	6ae2                	ld	s5,24(sp)
    800038c4:	6ba2                	ld	s7,8(sp)
    800038c6:	6c02                	ld	s8,0(sp)
    }
    ret = (i == n ? n : -1);
    800038c8:	033a1c63          	bne	s4,s3,80003900 <filewrite+0x126>
    800038cc:	8552                	mv	a0,s4
    800038ce:	79a2                	ld	s3,40(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800038d0:	60a6                	ld	ra,72(sp)
    800038d2:	6406                	ld	s0,64(sp)
    800038d4:	7942                	ld	s2,48(sp)
    800038d6:	7a02                	ld	s4,32(sp)
    800038d8:	6b42                	ld	s6,16(sp)
    800038da:	6161                	addi	sp,sp,80
    800038dc:	8082                	ret
    800038de:	fc26                	sd	s1,56(sp)
    800038e0:	f44e                	sd	s3,40(sp)
    800038e2:	ec56                	sd	s5,24(sp)
    800038e4:	e45e                	sd	s7,8(sp)
    800038e6:	e062                	sd	s8,0(sp)
    panic("filewrite");
    800038e8:	00004517          	auipc	a0,0x4
    800038ec:	c4050513          	addi	a0,a0,-960 # 80007528 <etext+0x528>
    800038f0:	25e020ef          	jal	80005b4e <panic>
    return -1;
    800038f4:	557d                	li	a0,-1
}
    800038f6:	8082                	ret
      return -1;
    800038f8:	557d                	li	a0,-1
    800038fa:	bfd9                	j	800038d0 <filewrite+0xf6>
    800038fc:	557d                	li	a0,-1
    800038fe:	bfc9                	j	800038d0 <filewrite+0xf6>
    ret = (i == n ? n : -1);
    80003900:	557d                	li	a0,-1
    80003902:	79a2                	ld	s3,40(sp)
    80003904:	b7f1                	j	800038d0 <filewrite+0xf6>

0000000080003906 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    80003906:	7179                	addi	sp,sp,-48
    80003908:	f406                	sd	ra,40(sp)
    8000390a:	f022                	sd	s0,32(sp)
    8000390c:	ec26                	sd	s1,24(sp)
    8000390e:	e052                	sd	s4,0(sp)
    80003910:	1800                	addi	s0,sp,48
    80003912:	84aa                	mv	s1,a0
    80003914:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80003916:	0005b023          	sd	zero,0(a1)
    8000391a:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000391e:	c3bff0ef          	jal	80003558 <filealloc>
    80003922:	e088                	sd	a0,0(s1)
    80003924:	c549                	beqz	a0,800039ae <pipealloc+0xa8>
    80003926:	c33ff0ef          	jal	80003558 <filealloc>
    8000392a:	00aa3023          	sd	a0,0(s4)
    8000392e:	cd25                	beqz	a0,800039a6 <pipealloc+0xa0>
    80003930:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80003932:	fccfc0ef          	jal	800000fe <kalloc>
    80003936:	892a                	mv	s2,a0
    80003938:	c12d                	beqz	a0,8000399a <pipealloc+0x94>
    8000393a:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    8000393c:	4985                	li	s3,1
    8000393e:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80003942:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80003946:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000394a:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000394e:	00004597          	auipc	a1,0x4
    80003952:	bea58593          	addi	a1,a1,-1046 # 80007538 <etext+0x538>
    80003956:	434020ef          	jal	80005d8a <initlock>
  (*f0)->type = FD_PIPE;
    8000395a:	609c                	ld	a5,0(s1)
    8000395c:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80003960:	609c                	ld	a5,0(s1)
    80003962:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80003966:	609c                	ld	a5,0(s1)
    80003968:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000396c:	609c                	ld	a5,0(s1)
    8000396e:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80003972:	000a3783          	ld	a5,0(s4)
    80003976:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000397a:	000a3783          	ld	a5,0(s4)
    8000397e:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80003982:	000a3783          	ld	a5,0(s4)
    80003986:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000398a:	000a3783          	ld	a5,0(s4)
    8000398e:	0127b823          	sd	s2,16(a5)
  return 0;
    80003992:	4501                	li	a0,0
    80003994:	6942                	ld	s2,16(sp)
    80003996:	69a2                	ld	s3,8(sp)
    80003998:	a01d                	j	800039be <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    8000399a:	6088                	ld	a0,0(s1)
    8000399c:	c119                	beqz	a0,800039a2 <pipealloc+0x9c>
    8000399e:	6942                	ld	s2,16(sp)
    800039a0:	a029                	j	800039aa <pipealloc+0xa4>
    800039a2:	6942                	ld	s2,16(sp)
    800039a4:	a029                	j	800039ae <pipealloc+0xa8>
    800039a6:	6088                	ld	a0,0(s1)
    800039a8:	c10d                	beqz	a0,800039ca <pipealloc+0xc4>
    fileclose(*f0);
    800039aa:	c53ff0ef          	jal	800035fc <fileclose>
  if(*f1)
    800039ae:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800039b2:	557d                	li	a0,-1
  if(*f1)
    800039b4:	c789                	beqz	a5,800039be <pipealloc+0xb8>
    fileclose(*f1);
    800039b6:	853e                	mv	a0,a5
    800039b8:	c45ff0ef          	jal	800035fc <fileclose>
  return -1;
    800039bc:	557d                	li	a0,-1
}
    800039be:	70a2                	ld	ra,40(sp)
    800039c0:	7402                	ld	s0,32(sp)
    800039c2:	64e2                	ld	s1,24(sp)
    800039c4:	6a02                	ld	s4,0(sp)
    800039c6:	6145                	addi	sp,sp,48
    800039c8:	8082                	ret
  return -1;
    800039ca:	557d                	li	a0,-1
    800039cc:	bfcd                	j	800039be <pipealloc+0xb8>

00000000800039ce <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800039ce:	1101                	addi	sp,sp,-32
    800039d0:	ec06                	sd	ra,24(sp)
    800039d2:	e822                	sd	s0,16(sp)
    800039d4:	e426                	sd	s1,8(sp)
    800039d6:	e04a                	sd	s2,0(sp)
    800039d8:	1000                	addi	s0,sp,32
    800039da:	84aa                	mv	s1,a0
    800039dc:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800039de:	42c020ef          	jal	80005e0a <acquire>
  if(writable){
    800039e2:	02090763          	beqz	s2,80003a10 <pipeclose+0x42>
    pi->writeopen = 0;
    800039e6:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800039ea:	21848513          	addi	a0,s1,536
    800039ee:	b5ffd0ef          	jal	8000154c <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800039f2:	2204b783          	ld	a5,544(s1)
    800039f6:	e785                	bnez	a5,80003a1e <pipeclose+0x50>
    release(&pi->lock);
    800039f8:	8526                	mv	a0,s1
    800039fa:	4a8020ef          	jal	80005ea2 <release>
    kfree((char*)pi);
    800039fe:	8526                	mv	a0,s1
    80003a00:	e1cfc0ef          	jal	8000001c <kfree>
  } else
    release(&pi->lock);
}
    80003a04:	60e2                	ld	ra,24(sp)
    80003a06:	6442                	ld	s0,16(sp)
    80003a08:	64a2                	ld	s1,8(sp)
    80003a0a:	6902                	ld	s2,0(sp)
    80003a0c:	6105                	addi	sp,sp,32
    80003a0e:	8082                	ret
    pi->readopen = 0;
    80003a10:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80003a14:	21c48513          	addi	a0,s1,540
    80003a18:	b35fd0ef          	jal	8000154c <wakeup>
    80003a1c:	bfd9                	j	800039f2 <pipeclose+0x24>
    release(&pi->lock);
    80003a1e:	8526                	mv	a0,s1
    80003a20:	482020ef          	jal	80005ea2 <release>
}
    80003a24:	b7c5                	j	80003a04 <pipeclose+0x36>

0000000080003a26 <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    80003a26:	711d                	addi	sp,sp,-96
    80003a28:	ec86                	sd	ra,88(sp)
    80003a2a:	e8a2                	sd	s0,80(sp)
    80003a2c:	e4a6                	sd	s1,72(sp)
    80003a2e:	e0ca                	sd	s2,64(sp)
    80003a30:	fc4e                	sd	s3,56(sp)
    80003a32:	f852                	sd	s4,48(sp)
    80003a34:	f456                	sd	s5,40(sp)
    80003a36:	1080                	addi	s0,sp,96
    80003a38:	84aa                	mv	s1,a0
    80003a3a:	8aae                	mv	s5,a1
    80003a3c:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80003a3e:	c4efd0ef          	jal	80000e8c <myproc>
    80003a42:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    80003a44:	8526                	mv	a0,s1
    80003a46:	3c4020ef          	jal	80005e0a <acquire>
  while(i < n){
    80003a4a:	0b405a63          	blez	s4,80003afe <pipewrite+0xd8>
    80003a4e:	f05a                	sd	s6,32(sp)
    80003a50:	ec5e                	sd	s7,24(sp)
    80003a52:	e862                	sd	s8,16(sp)
  int i = 0;
    80003a54:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80003a56:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80003a58:	21848c13          	addi	s8,s1,536
      sleep(&pi->nwrite, &pi->lock);
    80003a5c:	21c48b93          	addi	s7,s1,540
    80003a60:	a81d                	j	80003a96 <pipewrite+0x70>
      release(&pi->lock);
    80003a62:	8526                	mv	a0,s1
    80003a64:	43e020ef          	jal	80005ea2 <release>
      return -1;
    80003a68:	597d                	li	s2,-1
    80003a6a:	7b02                	ld	s6,32(sp)
    80003a6c:	6be2                	ld	s7,24(sp)
    80003a6e:	6c42                	ld	s8,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80003a70:	854a                	mv	a0,s2
    80003a72:	60e6                	ld	ra,88(sp)
    80003a74:	6446                	ld	s0,80(sp)
    80003a76:	64a6                	ld	s1,72(sp)
    80003a78:	6906                	ld	s2,64(sp)
    80003a7a:	79e2                	ld	s3,56(sp)
    80003a7c:	7a42                	ld	s4,48(sp)
    80003a7e:	7aa2                	ld	s5,40(sp)
    80003a80:	6125                	addi	sp,sp,96
    80003a82:	8082                	ret
      wakeup(&pi->nread);
    80003a84:	8562                	mv	a0,s8
    80003a86:	ac7fd0ef          	jal	8000154c <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    80003a8a:	85a6                	mv	a1,s1
    80003a8c:	855e                	mv	a0,s7
    80003a8e:	a73fd0ef          	jal	80001500 <sleep>
  while(i < n){
    80003a92:	05495b63          	bge	s2,s4,80003ae8 <pipewrite+0xc2>
    if(pi->readopen == 0 || killed(pr)){
    80003a96:	2204a783          	lw	a5,544(s1)
    80003a9a:	d7e1                	beqz	a5,80003a62 <pipewrite+0x3c>
    80003a9c:	854e                	mv	a0,s3
    80003a9e:	ca7fd0ef          	jal	80001744 <killed>
    80003aa2:	f161                	bnez	a0,80003a62 <pipewrite+0x3c>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    80003aa4:	2184a783          	lw	a5,536(s1)
    80003aa8:	21c4a703          	lw	a4,540(s1)
    80003aac:	2007879b          	addiw	a5,a5,512
    80003ab0:	fcf70ae3          	beq	a4,a5,80003a84 <pipewrite+0x5e>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80003ab4:	4685                	li	a3,1
    80003ab6:	01590633          	add	a2,s2,s5
    80003aba:	faf40593          	addi	a1,s0,-81
    80003abe:	0509b503          	ld	a0,80(s3)
    80003ac2:	9cafd0ef          	jal	80000c8c <copyin>
    80003ac6:	03650e63          	beq	a0,s6,80003b02 <pipewrite+0xdc>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    80003aca:	21c4a783          	lw	a5,540(s1)
    80003ace:	0017871b          	addiw	a4,a5,1
    80003ad2:	20e4ae23          	sw	a4,540(s1)
    80003ad6:	1ff7f793          	andi	a5,a5,511
    80003ada:	97a6                	add	a5,a5,s1
    80003adc:	faf44703          	lbu	a4,-81(s0)
    80003ae0:	00e78c23          	sb	a4,24(a5)
      i++;
    80003ae4:	2905                	addiw	s2,s2,1
    80003ae6:	b775                	j	80003a92 <pipewrite+0x6c>
    80003ae8:	7b02                	ld	s6,32(sp)
    80003aea:	6be2                	ld	s7,24(sp)
    80003aec:	6c42                	ld	s8,16(sp)
  wakeup(&pi->nread);
    80003aee:	21848513          	addi	a0,s1,536
    80003af2:	a5bfd0ef          	jal	8000154c <wakeup>
  release(&pi->lock);
    80003af6:	8526                	mv	a0,s1
    80003af8:	3aa020ef          	jal	80005ea2 <release>
  return i;
    80003afc:	bf95                	j	80003a70 <pipewrite+0x4a>
  int i = 0;
    80003afe:	4901                	li	s2,0
    80003b00:	b7fd                	j	80003aee <pipewrite+0xc8>
    80003b02:	7b02                	ld	s6,32(sp)
    80003b04:	6be2                	ld	s7,24(sp)
    80003b06:	6c42                	ld	s8,16(sp)
    80003b08:	b7dd                	j	80003aee <pipewrite+0xc8>

0000000080003b0a <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80003b0a:	715d                	addi	sp,sp,-80
    80003b0c:	e486                	sd	ra,72(sp)
    80003b0e:	e0a2                	sd	s0,64(sp)
    80003b10:	fc26                	sd	s1,56(sp)
    80003b12:	f84a                	sd	s2,48(sp)
    80003b14:	f44e                	sd	s3,40(sp)
    80003b16:	f052                	sd	s4,32(sp)
    80003b18:	ec56                	sd	s5,24(sp)
    80003b1a:	0880                	addi	s0,sp,80
    80003b1c:	84aa                	mv	s1,a0
    80003b1e:	892e                	mv	s2,a1
    80003b20:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    80003b22:	b6afd0ef          	jal	80000e8c <myproc>
    80003b26:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80003b28:	8526                	mv	a0,s1
    80003b2a:	2e0020ef          	jal	80005e0a <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003b2e:	2184a703          	lw	a4,536(s1)
    80003b32:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80003b36:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003b3a:	02f71563          	bne	a4,a5,80003b64 <piperead+0x5a>
    80003b3e:	2244a783          	lw	a5,548(s1)
    80003b42:	cb85                	beqz	a5,80003b72 <piperead+0x68>
    if(killed(pr)){
    80003b44:	8552                	mv	a0,s4
    80003b46:	bfffd0ef          	jal	80001744 <killed>
    80003b4a:	ed19                	bnez	a0,80003b68 <piperead+0x5e>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80003b4c:	85a6                	mv	a1,s1
    80003b4e:	854e                	mv	a0,s3
    80003b50:	9b1fd0ef          	jal	80001500 <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80003b54:	2184a703          	lw	a4,536(s1)
    80003b58:	21c4a783          	lw	a5,540(s1)
    80003b5c:	fef701e3          	beq	a4,a5,80003b3e <piperead+0x34>
    80003b60:	e85a                	sd	s6,16(sp)
    80003b62:	a809                	j	80003b74 <piperead+0x6a>
    80003b64:	e85a                	sd	s6,16(sp)
    80003b66:	a039                	j	80003b74 <piperead+0x6a>
      release(&pi->lock);
    80003b68:	8526                	mv	a0,s1
    80003b6a:	338020ef          	jal	80005ea2 <release>
      return -1;
    80003b6e:	59fd                	li	s3,-1
    80003b70:	a8b1                	j	80003bcc <piperead+0xc2>
    80003b72:	e85a                	sd	s6,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003b74:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread++ % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80003b76:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003b78:	05505263          	blez	s5,80003bbc <piperead+0xb2>
    if(pi->nread == pi->nwrite)
    80003b7c:	2184a783          	lw	a5,536(s1)
    80003b80:	21c4a703          	lw	a4,540(s1)
    80003b84:	02f70c63          	beq	a4,a5,80003bbc <piperead+0xb2>
    ch = pi->data[pi->nread++ % PIPESIZE];
    80003b88:	0017871b          	addiw	a4,a5,1
    80003b8c:	20e4ac23          	sw	a4,536(s1)
    80003b90:	1ff7f793          	andi	a5,a5,511
    80003b94:	97a6                	add	a5,a5,s1
    80003b96:	0187c783          	lbu	a5,24(a5)
    80003b9a:	faf40fa3          	sb	a5,-65(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1)
    80003b9e:	4685                	li	a3,1
    80003ba0:	fbf40613          	addi	a2,s0,-65
    80003ba4:	85ca                	mv	a1,s2
    80003ba6:	050a3503          	ld	a0,80(s4)
    80003baa:	ffffc0ef          	jal	80000ba8 <copyout>
    80003bae:	01650763          	beq	a0,s6,80003bbc <piperead+0xb2>
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80003bb2:	2985                	addiw	s3,s3,1
    80003bb4:	0905                	addi	s2,s2,1
    80003bb6:	fd3a93e3          	bne	s5,s3,80003b7c <piperead+0x72>
    80003bba:	89d6                	mv	s3,s5
      break;
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    80003bbc:	21c48513          	addi	a0,s1,540
    80003bc0:	98dfd0ef          	jal	8000154c <wakeup>
  release(&pi->lock);
    80003bc4:	8526                	mv	a0,s1
    80003bc6:	2dc020ef          	jal	80005ea2 <release>
    80003bca:	6b42                	ld	s6,16(sp)
  return i;
}
    80003bcc:	854e                	mv	a0,s3
    80003bce:	60a6                	ld	ra,72(sp)
    80003bd0:	6406                	ld	s0,64(sp)
    80003bd2:	74e2                	ld	s1,56(sp)
    80003bd4:	7942                	ld	s2,48(sp)
    80003bd6:	79a2                	ld	s3,40(sp)
    80003bd8:	7a02                	ld	s4,32(sp)
    80003bda:	6ae2                	ld	s5,24(sp)
    80003bdc:	6161                	addi	sp,sp,80
    80003bde:	8082                	ret

0000000080003be0 <flags2perm>:

static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80003be0:	1141                	addi	sp,sp,-16
    80003be2:	e422                	sd	s0,8(sp)
    80003be4:	0800                	addi	s0,sp,16
    80003be6:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80003be8:	8905                	andi	a0,a0,1
    80003bea:	050e                	slli	a0,a0,0x3
      perm = PTE_X;
    if(flags & 0x2)
    80003bec:	8b89                	andi	a5,a5,2
    80003bee:	c399                	beqz	a5,80003bf4 <flags2perm+0x14>
      perm |= PTE_W;
    80003bf0:	00456513          	ori	a0,a0,4
    return perm;
}
    80003bf4:	6422                	ld	s0,8(sp)
    80003bf6:	0141                	addi	sp,sp,16
    80003bf8:	8082                	ret

0000000080003bfa <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80003bfa:	df010113          	addi	sp,sp,-528
    80003bfe:	20113423          	sd	ra,520(sp)
    80003c02:	20813023          	sd	s0,512(sp)
    80003c06:	ffa6                	sd	s1,504(sp)
    80003c08:	fbca                	sd	s2,496(sp)
    80003c0a:	0c00                	addi	s0,sp,528
    80003c0c:	892a                	mv	s2,a0
    80003c0e:	dea43c23          	sd	a0,-520(s0)
    80003c12:	e0b43023          	sd	a1,-512(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable;
  struct proc *p = myproc();
    80003c16:	a76fd0ef          	jal	80000e8c <myproc>
    80003c1a:	84aa                	mv	s1,a0

  begin_op();
    80003c1c:	dd4ff0ef          	jal	800031f0 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80003c20:	854a                	mv	a0,s2
    80003c22:	bfaff0ef          	jal	8000301c <namei>
    80003c26:	c931                	beqz	a0,80003c7a <kexec+0x80>
    80003c28:	f3d2                	sd	s4,480(sp)
    80003c2a:	8a2a                	mv	s4,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80003c2c:	bdbfe0ef          	jal	80002806 <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80003c30:	04000713          	li	a4,64
    80003c34:	4681                	li	a3,0
    80003c36:	e5040613          	addi	a2,s0,-432
    80003c3a:	4581                	li	a1,0
    80003c3c:	8552                	mv	a0,s4
    80003c3e:	f59fe0ef          	jal	80002b96 <readi>
    80003c42:	04000793          	li	a5,64
    80003c46:	00f51a63          	bne	a0,a5,80003c5a <kexec+0x60>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    80003c4a:	e5042703          	lw	a4,-432(s0)
    80003c4e:	464c47b7          	lui	a5,0x464c4
    80003c52:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    80003c56:	02f70663          	beq	a4,a5,80003c82 <kexec+0x88>

 bad:
  if(pagetable)
    proc_freepagetable(pagetable, sz);
  if(ip){
    iunlockput(ip);
    80003c5a:	8552                	mv	a0,s4
    80003c5c:	db5fe0ef          	jal	80002a10 <iunlockput>
    end_op();
    80003c60:	dfaff0ef          	jal	8000325a <end_op>
  }
  return -1;
    80003c64:	557d                	li	a0,-1
    80003c66:	7a1e                	ld	s4,480(sp)
}
    80003c68:	20813083          	ld	ra,520(sp)
    80003c6c:	20013403          	ld	s0,512(sp)
    80003c70:	74fe                	ld	s1,504(sp)
    80003c72:	795e                	ld	s2,496(sp)
    80003c74:	21010113          	addi	sp,sp,528
    80003c78:	8082                	ret
    end_op();
    80003c7a:	de0ff0ef          	jal	8000325a <end_op>
    return -1;
    80003c7e:	557d                	li	a0,-1
    80003c80:	b7e5                	j	80003c68 <kexec+0x6e>
    80003c82:	ebda                	sd	s6,464(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    80003c84:	8526                	mv	a0,s1
    80003c86:	b0cfd0ef          	jal	80000f92 <proc_pagetable>
    80003c8a:	8b2a                	mv	s6,a0
    80003c8c:	2c050b63          	beqz	a0,80003f62 <kexec+0x368>
    80003c90:	f7ce                	sd	s3,488(sp)
    80003c92:	efd6                	sd	s5,472(sp)
    80003c94:	e7de                	sd	s7,456(sp)
    80003c96:	e3e2                	sd	s8,448(sp)
    80003c98:	ff66                	sd	s9,440(sp)
    80003c9a:	fb6a                	sd	s10,432(sp)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003c9c:	e7042d03          	lw	s10,-400(s0)
    80003ca0:	e8845783          	lhu	a5,-376(s0)
    80003ca4:	12078963          	beqz	a5,80003dd6 <kexec+0x1dc>
    80003ca8:	f76e                	sd	s11,424(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003caa:	4901                	li	s2,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003cac:	4d81                	li	s11,0
    if(ph.vaddr % PGSIZE != 0)
    80003cae:	6c85                	lui	s9,0x1
    80003cb0:	fffc8793          	addi	a5,s9,-1 # fff <_entry-0x7ffff001>
    80003cb4:	def43823          	sd	a5,-528(s0)

  for(i = 0; i < sz; i += PGSIZE){
    pa = walkaddr(pagetable, va + i);
    if(pa == 0)
      panic("loadseg: address should exist");
    if(sz - i < PGSIZE)
    80003cb8:	6a85                	lui	s5,0x1
    80003cba:	a085                	j	80003d1a <kexec+0x120>
      panic("loadseg: address should exist");
    80003cbc:	00004517          	auipc	a0,0x4
    80003cc0:	88450513          	addi	a0,a0,-1916 # 80007540 <etext+0x540>
    80003cc4:	68b010ef          	jal	80005b4e <panic>
    if(sz - i < PGSIZE)
    80003cc8:	2481                	sext.w	s1,s1
      n = sz - i;
    else
      n = PGSIZE;
    if(readi(ip, 0, (uint64)pa, offset+i, n) != n)
    80003cca:	8726                	mv	a4,s1
    80003ccc:	012c06bb          	addw	a3,s8,s2
    80003cd0:	4581                	li	a1,0
    80003cd2:	8552                	mv	a0,s4
    80003cd4:	ec3fe0ef          	jal	80002b96 <readi>
    80003cd8:	2501                	sext.w	a0,a0
    80003cda:	24a49a63          	bne	s1,a0,80003f2e <kexec+0x334>
  for(i = 0; i < sz; i += PGSIZE){
    80003cde:	012a893b          	addw	s2,s5,s2
    80003ce2:	03397363          	bgeu	s2,s3,80003d08 <kexec+0x10e>
    pa = walkaddr(pagetable, va + i);
    80003ce6:	02091593          	slli	a1,s2,0x20
    80003cea:	9181                	srli	a1,a1,0x20
    80003cec:	95de                	add	a1,a1,s7
    80003cee:	855a                	mv	a0,s6
    80003cf0:	f6cfc0ef          	jal	8000045c <walkaddr>
    80003cf4:	862a                	mv	a2,a0
    if(pa == 0)
    80003cf6:	d179                	beqz	a0,80003cbc <kexec+0xc2>
    if(sz - i < PGSIZE)
    80003cf8:	412984bb          	subw	s1,s3,s2
    80003cfc:	0004879b          	sext.w	a5,s1
    80003d00:	fcfcf4e3          	bgeu	s9,a5,80003cc8 <kexec+0xce>
    80003d04:	84d6                	mv	s1,s5
    80003d06:	b7c9                	j	80003cc8 <kexec+0xce>
    sz = sz1;
    80003d08:	e0843903          	ld	s2,-504(s0)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    80003d0c:	2d85                	addiw	s11,s11,1
    80003d0e:	038d0d1b          	addiw	s10,s10,56 # 1038 <_entry-0x7fffefc8>
    80003d12:	e8845783          	lhu	a5,-376(s0)
    80003d16:	08fdd063          	bge	s11,a5,80003d96 <kexec+0x19c>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    80003d1a:	2d01                	sext.w	s10,s10
    80003d1c:	03800713          	li	a4,56
    80003d20:	86ea                	mv	a3,s10
    80003d22:	e1840613          	addi	a2,s0,-488
    80003d26:	4581                	li	a1,0
    80003d28:	8552                	mv	a0,s4
    80003d2a:	e6dfe0ef          	jal	80002b96 <readi>
    80003d2e:	03800793          	li	a5,56
    80003d32:	1cf51663          	bne	a0,a5,80003efe <kexec+0x304>
    if(ph.type != ELF_PROG_LOAD)
    80003d36:	e1842783          	lw	a5,-488(s0)
    80003d3a:	4705                	li	a4,1
    80003d3c:	fce798e3          	bne	a5,a4,80003d0c <kexec+0x112>
    if(ph.memsz < ph.filesz)
    80003d40:	e4043483          	ld	s1,-448(s0)
    80003d44:	e3843783          	ld	a5,-456(s0)
    80003d48:	1af4ef63          	bltu	s1,a5,80003f06 <kexec+0x30c>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80003d4c:	e2843783          	ld	a5,-472(s0)
    80003d50:	94be                	add	s1,s1,a5
    80003d52:	1af4ee63          	bltu	s1,a5,80003f0e <kexec+0x314>
    if(ph.vaddr % PGSIZE != 0)
    80003d56:	df043703          	ld	a4,-528(s0)
    80003d5a:	8ff9                	and	a5,a5,a4
    80003d5c:	1a079d63          	bnez	a5,80003f16 <kexec+0x31c>
    if((sz1 = uvmalloc(pagetable, sz, ph.vaddr + ph.memsz, flags2perm(ph.flags))) == 0)
    80003d60:	e1c42503          	lw	a0,-484(s0)
    80003d64:	e7dff0ef          	jal	80003be0 <flags2perm>
    80003d68:	86aa                	mv	a3,a0
    80003d6a:	8626                	mv	a2,s1
    80003d6c:	85ca                	mv	a1,s2
    80003d6e:	855a                	mv	a0,s6
    80003d70:	9c5fc0ef          	jal	80000734 <uvmalloc>
    80003d74:	e0a43423          	sd	a0,-504(s0)
    80003d78:	1a050363          	beqz	a0,80003f1e <kexec+0x324>
    if(loadseg(pagetable, ph.vaddr, ip, ph.off, ph.filesz) < 0)
    80003d7c:	e2843b83          	ld	s7,-472(s0)
    80003d80:	e2042c03          	lw	s8,-480(s0)
    80003d84:	e3842983          	lw	s3,-456(s0)
  for(i = 0; i < sz; i += PGSIZE){
    80003d88:	00098463          	beqz	s3,80003d90 <kexec+0x196>
    80003d8c:	4901                	li	s2,0
    80003d8e:	bfa1                	j	80003ce6 <kexec+0xec>
    sz = sz1;
    80003d90:	e0843903          	ld	s2,-504(s0)
    80003d94:	bfa5                	j	80003d0c <kexec+0x112>
    80003d96:	7dba                	ld	s11,424(sp)
  iunlockput(ip);
    80003d98:	8552                	mv	a0,s4
    80003d9a:	c77fe0ef          	jal	80002a10 <iunlockput>
  end_op();
    80003d9e:	cbcff0ef          	jal	8000325a <end_op>
  p = myproc();
    80003da2:	8eafd0ef          	jal	80000e8c <myproc>
    80003da6:	8aaa                	mv	s5,a0
  uint64 oldsz = p->sz;
    80003da8:	04853c83          	ld	s9,72(a0)
  sz = PGROUNDUP(sz);
    80003dac:	6985                	lui	s3,0x1
    80003dae:	19fd                	addi	s3,s3,-1 # fff <_entry-0x7ffff001>
    80003db0:	99ca                	add	s3,s3,s2
    80003db2:	77fd                	lui	a5,0xfffff
    80003db4:	00f9f9b3          	and	s3,s3,a5
  if((sz1 = uvmalloc(pagetable, sz, sz + (USERSTACK+1)*PGSIZE, PTE_W)) == 0)
    80003db8:	4691                	li	a3,4
    80003dba:	6609                	lui	a2,0x2
    80003dbc:	964e                	add	a2,a2,s3
    80003dbe:	85ce                	mv	a1,s3
    80003dc0:	855a                	mv	a0,s6
    80003dc2:	973fc0ef          	jal	80000734 <uvmalloc>
    80003dc6:	892a                	mv	s2,a0
    80003dc8:	e0a43423          	sd	a0,-504(s0)
    80003dcc:	e519                	bnez	a0,80003dda <kexec+0x1e0>
  if(pagetable)
    80003dce:	e1343423          	sd	s3,-504(s0)
    80003dd2:	4a01                	li	s4,0
    80003dd4:	aab1                	j	80003f30 <kexec+0x336>
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase;
    80003dd6:	4901                	li	s2,0
    80003dd8:	b7c1                	j	80003d98 <kexec+0x19e>
  uvmclear(pagetable, sz-(USERSTACK+1)*PGSIZE);
    80003dda:	75f9                	lui	a1,0xffffe
    80003ddc:	95aa                	add	a1,a1,a0
    80003dde:	855a                	mv	a0,s6
    80003de0:	b2bfc0ef          	jal	8000090a <uvmclear>
  stackbase = sp - USERSTACK*PGSIZE;
    80003de4:	7bfd                	lui	s7,0xfffff
    80003de6:	9bca                	add	s7,s7,s2
  for(argc = 0; argv[argc]; argc++) {
    80003de8:	e0043783          	ld	a5,-512(s0)
    80003dec:	6388                	ld	a0,0(a5)
    80003dee:	cd39                	beqz	a0,80003e4c <kexec+0x252>
    80003df0:	e9040993          	addi	s3,s0,-368
    80003df4:	f9040c13          	addi	s8,s0,-112
    80003df8:	4481                	li	s1,0
    sp -= strlen(argv[argc]) + 1;
    80003dfa:	cc4fc0ef          	jal	800002be <strlen>
    80003dfe:	0015079b          	addiw	a5,a0,1
    80003e02:	40f907b3          	sub	a5,s2,a5
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80003e06:	ff07f913          	andi	s2,a5,-16
    if(sp < stackbase)
    80003e0a:	11796e63          	bltu	s2,s7,80003f26 <kexec+0x32c>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80003e0e:	e0043d03          	ld	s10,-512(s0)
    80003e12:	000d3a03          	ld	s4,0(s10)
    80003e16:	8552                	mv	a0,s4
    80003e18:	ca6fc0ef          	jal	800002be <strlen>
    80003e1c:	0015069b          	addiw	a3,a0,1
    80003e20:	8652                	mv	a2,s4
    80003e22:	85ca                	mv	a1,s2
    80003e24:	855a                	mv	a0,s6
    80003e26:	d83fc0ef          	jal	80000ba8 <copyout>
    80003e2a:	10054063          	bltz	a0,80003f2a <kexec+0x330>
    ustack[argc] = sp;
    80003e2e:	0129b023          	sd	s2,0(s3)
  for(argc = 0; argv[argc]; argc++) {
    80003e32:	0485                	addi	s1,s1,1
    80003e34:	008d0793          	addi	a5,s10,8
    80003e38:	e0f43023          	sd	a5,-512(s0)
    80003e3c:	008d3503          	ld	a0,8(s10)
    80003e40:	c909                	beqz	a0,80003e52 <kexec+0x258>
    if(argc >= MAXARG)
    80003e42:	09a1                	addi	s3,s3,8
    80003e44:	fb899be3          	bne	s3,s8,80003dfa <kexec+0x200>
  ip = 0;
    80003e48:	4a01                	li	s4,0
    80003e4a:	a0dd                	j	80003f30 <kexec+0x336>
  sp = sz;
    80003e4c:	e0843903          	ld	s2,-504(s0)
  for(argc = 0; argv[argc]; argc++) {
    80003e50:	4481                	li	s1,0
  ustack[argc] = 0;
    80003e52:	00349793          	slli	a5,s1,0x3
    80003e56:	f9078793          	addi	a5,a5,-112 # ffffffffffffef90 <end+0xffffffff7ffd1978>
    80003e5a:	97a2                	add	a5,a5,s0
    80003e5c:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80003e60:	00148693          	addi	a3,s1,1
    80003e64:	068e                	slli	a3,a3,0x3
    80003e66:	40d90933          	sub	s2,s2,a3
  sp -= sp % 16;
    80003e6a:	ff097913          	andi	s2,s2,-16
  sz = sz1;
    80003e6e:	e0843983          	ld	s3,-504(s0)
  if(sp < stackbase)
    80003e72:	f5796ee3          	bltu	s2,s7,80003dce <kexec+0x1d4>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80003e76:	e9040613          	addi	a2,s0,-368
    80003e7a:	85ca                	mv	a1,s2
    80003e7c:	855a                	mv	a0,s6
    80003e7e:	d2bfc0ef          	jal	80000ba8 <copyout>
    80003e82:	0e054263          	bltz	a0,80003f66 <kexec+0x36c>
  p->trapframe->a1 = sp;
    80003e86:	058ab783          	ld	a5,88(s5) # 1058 <_entry-0x7fffefa8>
    80003e8a:	0727bc23          	sd	s2,120(a5)
  for(last=s=path; *s; s++)
    80003e8e:	df843783          	ld	a5,-520(s0)
    80003e92:	0007c703          	lbu	a4,0(a5)
    80003e96:	cf11                	beqz	a4,80003eb2 <kexec+0x2b8>
    80003e98:	0785                	addi	a5,a5,1
    if(*s == '/')
    80003e9a:	02f00693          	li	a3,47
    80003e9e:	a039                	j	80003eac <kexec+0x2b2>
      last = s+1;
    80003ea0:	def43c23          	sd	a5,-520(s0)
  for(last=s=path; *s; s++)
    80003ea4:	0785                	addi	a5,a5,1
    80003ea6:	fff7c703          	lbu	a4,-1(a5)
    80003eaa:	c701                	beqz	a4,80003eb2 <kexec+0x2b8>
    if(*s == '/')
    80003eac:	fed71ce3          	bne	a4,a3,80003ea4 <kexec+0x2aa>
    80003eb0:	bfc5                	j	80003ea0 <kexec+0x2a6>
  safestrcpy(p->name, last, sizeof(p->name));
    80003eb2:	4641                	li	a2,16
    80003eb4:	df843583          	ld	a1,-520(s0)
    80003eb8:	158a8513          	addi	a0,s5,344
    80003ebc:	bd0fc0ef          	jal	8000028c <safestrcpy>
  oldpagetable = p->pagetable;
    80003ec0:	050ab503          	ld	a0,80(s5)
  p->pagetable = pagetable;
    80003ec4:	056ab823          	sd	s6,80(s5)
  p->sz = sz;
    80003ec8:	e0843783          	ld	a5,-504(s0)
    80003ecc:	04fab423          	sd	a5,72(s5)
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
    80003ed0:	058ab783          	ld	a5,88(s5)
    80003ed4:	e6843703          	ld	a4,-408(s0)
    80003ed8:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80003eda:	058ab783          	ld	a5,88(s5)
    80003ede:	0327b823          	sd	s2,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80003ee2:	85e6                	mv	a1,s9
    80003ee4:	932fd0ef          	jal	80001016 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80003ee8:	0004851b          	sext.w	a0,s1
    80003eec:	79be                	ld	s3,488(sp)
    80003eee:	7a1e                	ld	s4,480(sp)
    80003ef0:	6afe                	ld	s5,472(sp)
    80003ef2:	6b5e                	ld	s6,464(sp)
    80003ef4:	6bbe                	ld	s7,456(sp)
    80003ef6:	6c1e                	ld	s8,448(sp)
    80003ef8:	7cfa                	ld	s9,440(sp)
    80003efa:	7d5a                	ld	s10,432(sp)
    80003efc:	b3b5                	j	80003c68 <kexec+0x6e>
    80003efe:	e1243423          	sd	s2,-504(s0)
    80003f02:	7dba                	ld	s11,424(sp)
    80003f04:	a035                	j	80003f30 <kexec+0x336>
    80003f06:	e1243423          	sd	s2,-504(s0)
    80003f0a:	7dba                	ld	s11,424(sp)
    80003f0c:	a015                	j	80003f30 <kexec+0x336>
    80003f0e:	e1243423          	sd	s2,-504(s0)
    80003f12:	7dba                	ld	s11,424(sp)
    80003f14:	a831                	j	80003f30 <kexec+0x336>
    80003f16:	e1243423          	sd	s2,-504(s0)
    80003f1a:	7dba                	ld	s11,424(sp)
    80003f1c:	a811                	j	80003f30 <kexec+0x336>
    80003f1e:	e1243423          	sd	s2,-504(s0)
    80003f22:	7dba                	ld	s11,424(sp)
    80003f24:	a031                	j	80003f30 <kexec+0x336>
  ip = 0;
    80003f26:	4a01                	li	s4,0
    80003f28:	a021                	j	80003f30 <kexec+0x336>
    80003f2a:	4a01                	li	s4,0
  if(pagetable)
    80003f2c:	a011                	j	80003f30 <kexec+0x336>
    80003f2e:	7dba                	ld	s11,424(sp)
    proc_freepagetable(pagetable, sz);
    80003f30:	e0843583          	ld	a1,-504(s0)
    80003f34:	855a                	mv	a0,s6
    80003f36:	8e0fd0ef          	jal	80001016 <proc_freepagetable>
  return -1;
    80003f3a:	557d                	li	a0,-1
  if(ip){
    80003f3c:	000a1b63          	bnez	s4,80003f52 <kexec+0x358>
    80003f40:	79be                	ld	s3,488(sp)
    80003f42:	7a1e                	ld	s4,480(sp)
    80003f44:	6afe                	ld	s5,472(sp)
    80003f46:	6b5e                	ld	s6,464(sp)
    80003f48:	6bbe                	ld	s7,456(sp)
    80003f4a:	6c1e                	ld	s8,448(sp)
    80003f4c:	7cfa                	ld	s9,440(sp)
    80003f4e:	7d5a                	ld	s10,432(sp)
    80003f50:	bb21                	j	80003c68 <kexec+0x6e>
    80003f52:	79be                	ld	s3,488(sp)
    80003f54:	6afe                	ld	s5,472(sp)
    80003f56:	6b5e                	ld	s6,464(sp)
    80003f58:	6bbe                	ld	s7,456(sp)
    80003f5a:	6c1e                	ld	s8,448(sp)
    80003f5c:	7cfa                	ld	s9,440(sp)
    80003f5e:	7d5a                	ld	s10,432(sp)
    80003f60:	b9ed                	j	80003c5a <kexec+0x60>
    80003f62:	6b5e                	ld	s6,464(sp)
    80003f64:	b9dd                	j	80003c5a <kexec+0x60>
  sz = sz1;
    80003f66:	e0843983          	ld	s3,-504(s0)
    80003f6a:	b595                	j	80003dce <kexec+0x1d4>

0000000080003f6c <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80003f6c:	1101                	addi	sp,sp,-32
    80003f6e:	ec06                	sd	ra,24(sp)
    80003f70:	e822                	sd	s0,16(sp)
    80003f72:	e426                	sd	s1,8(sp)
    80003f74:	1000                	addi	s0,sp,32
    80003f76:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80003f78:	f15fc0ef          	jal	80000e8c <myproc>
    80003f7c:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80003f7e:	0d050793          	addi	a5,a0,208
    80003f82:	4501                	li	a0,0
    80003f84:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80003f86:	6398                	ld	a4,0(a5)
    80003f88:	cb19                	beqz	a4,80003f9e <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80003f8a:	2505                	addiw	a0,a0,1
    80003f8c:	07a1                	addi	a5,a5,8
    80003f8e:	fed51ce3          	bne	a0,a3,80003f86 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80003f92:	557d                	li	a0,-1
}
    80003f94:	60e2                	ld	ra,24(sp)
    80003f96:	6442                	ld	s0,16(sp)
    80003f98:	64a2                	ld	s1,8(sp)
    80003f9a:	6105                	addi	sp,sp,32
    80003f9c:	8082                	ret
      p->ofile[fd] = f;
    80003f9e:	01a50793          	addi	a5,a0,26
    80003fa2:	078e                	slli	a5,a5,0x3
    80003fa4:	963e                	add	a2,a2,a5
    80003fa6:	e204                	sd	s1,0(a2)
      return fd;
    80003fa8:	b7f5                	j	80003f94 <fdalloc+0x28>

0000000080003faa <argfd>:
{
    80003faa:	7179                	addi	sp,sp,-48
    80003fac:	f406                	sd	ra,40(sp)
    80003fae:	f022                	sd	s0,32(sp)
    80003fb0:	ec26                	sd	s1,24(sp)
    80003fb2:	e84a                	sd	s2,16(sp)
    80003fb4:	1800                	addi	s0,sp,48
    80003fb6:	892e                	mv	s2,a1
    80003fb8:	84b2                	mv	s1,a2
  argint(n, &fd);
    80003fba:	fdc40593          	addi	a1,s0,-36
    80003fbe:	e53fd0ef          	jal	80001e10 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80003fc2:	fdc42703          	lw	a4,-36(s0)
    80003fc6:	47bd                	li	a5,15
    80003fc8:	02e7e963          	bltu	a5,a4,80003ffa <argfd+0x50>
    80003fcc:	ec1fc0ef          	jal	80000e8c <myproc>
    80003fd0:	fdc42703          	lw	a4,-36(s0)
    80003fd4:	01a70793          	addi	a5,a4,26
    80003fd8:	078e                	slli	a5,a5,0x3
    80003fda:	953e                	add	a0,a0,a5
    80003fdc:	611c                	ld	a5,0(a0)
    80003fde:	c385                	beqz	a5,80003ffe <argfd+0x54>
  if(pfd)
    80003fe0:	00090463          	beqz	s2,80003fe8 <argfd+0x3e>
    *pfd = fd;
    80003fe4:	00e92023          	sw	a4,0(s2)
  return 0;
    80003fe8:	4501                	li	a0,0
  if(pf)
    80003fea:	c091                	beqz	s1,80003fee <argfd+0x44>
    *pf = f;
    80003fec:	e09c                	sd	a5,0(s1)
}
    80003fee:	70a2                	ld	ra,40(sp)
    80003ff0:	7402                	ld	s0,32(sp)
    80003ff2:	64e2                	ld	s1,24(sp)
    80003ff4:	6942                	ld	s2,16(sp)
    80003ff6:	6145                	addi	sp,sp,48
    80003ff8:	8082                	ret
    return -1;
    80003ffa:	557d                	li	a0,-1
    80003ffc:	bfcd                	j	80003fee <argfd+0x44>
    80003ffe:	557d                	li	a0,-1
    80004000:	b7fd                	j	80003fee <argfd+0x44>

0000000080004002 <vma_writeback_and_unmap>:
{
    80004002:	7159                	addi	sp,sp,-112
    80004004:	f486                	sd	ra,104(sp)
    80004006:	f0a2                	sd	s0,96(sp)
    80004008:	e0d2                	sd	s4,64(sp)
    8000400a:	f062                	sd	s8,32(sp)
    8000400c:	1880                	addi	s0,sp,112
  int do_wb = (v->flags & MAP_SHARED) && (v->prot & PROT_WRITE);
    8000400e:	0105bc03          	ld	s8,16(a1) # ffffffffffffe010 <end+0xffffffff7ffd09f8>
    80004012:	4785                	li	a5,1
    80004014:	1782                	slli	a5,a5,0x20
    80004016:	0789                	addi	a5,a5,2
    80004018:	00fc7c33          	and	s8,s8,a5
  for (uint64 a = addr; a < addr + len; a += PGSIZE) {
    8000401c:	00d60a33          	add	s4,a2,a3
    80004020:	0d467863          	bgeu	a2,s4,800040f0 <vma_writeback_and_unmap+0xee>
    80004024:	eca6                	sd	s1,88(sp)
    80004026:	e8ca                	sd	s2,80(sp)
    80004028:	e4ce                	sd	s3,72(sp)
    8000402a:	fc56                	sd	s5,56(sp)
    8000402c:	f85a                	sd	s6,48(sp)
    8000402e:	f45e                	sd	s7,40(sp)
    80004030:	ec66                	sd	s9,24(sp)
    80004032:	8aaa                	mv	s5,a0
    80004034:	8cae                	mv	s9,a1
    80004036:	8932                	mv	s2,a2
      if (do_wb && v->f && v->f->type == FD_INODE) {
    80004038:	8bbe                	mv	s7,a5
  for (uint64 a = addr; a < addr + len; a += PGSIZE) {
    8000403a:	6b05                	lui	s6,0x1
    8000403c:	a80d                	j	8000406e <vma_writeback_and_unmap+0x6c>
          (void) writei(v->f->ip, 0, (uint64)pa, file_off, n);
    8000403e:	0007871b          	sext.w	a4,a5
    80004042:	86ee                	mv	a3,s11
    80004044:	864e                	mv	a2,s3
    80004046:	4581                	li	a1,0
    80004048:	c4bfe0ef          	jal	80002c92 <writei>
        iunlock(v->f->ip);
    8000404c:	018cb783          	ld	a5,24(s9)
    80004050:	6f88                	ld	a0,24(a5)
    80004052:	863fe0ef          	jal	800028b4 <iunlock>
        end_op();
    80004056:	a04ff0ef          	jal	8000325a <end_op>
    8000405a:	6d42                	ld	s10,16(sp)
    8000405c:	6da2                	ld	s11,8(sp)
      kfree((void *)pa);
    8000405e:	854e                	mv	a0,s3
    80004060:	fbdfb0ef          	jal	8000001c <kfree>
      *pte = 0;
    80004064:	0004b023          	sd	zero,0(s1)
  for (uint64 a = addr; a < addr + len; a += PGSIZE) {
    80004068:	995a                	add	s2,s2,s6
    8000406a:	07497c63          	bgeu	s2,s4,800040e2 <vma_writeback_and_unmap+0xe0>
    pte_t *pte = walk(p->pagetable, a, 0);
    8000406e:	4601                	li	a2,0
    80004070:	85ca                	mv	a1,s2
    80004072:	050ab503          	ld	a0,80(s5)
    80004076:	b4cfc0ef          	jal	800003c2 <walk>
    8000407a:	84aa                	mv	s1,a0
    if (pte && (*pte & PTE_V)) {
    8000407c:	d575                	beqz	a0,80004068 <vma_writeback_and_unmap+0x66>
    8000407e:	611c                	ld	a5,0(a0)
    80004080:	0017f713          	andi	a4,a5,1
    80004084:	d375                	beqz	a4,80004068 <vma_writeback_and_unmap+0x66>
      uint64 pa = PTE2PA(*pte);
    80004086:	83a9                	srli	a5,a5,0xa
    80004088:	00c79993          	slli	s3,a5,0xc
      if (do_wb && v->f && v->f->type == FD_INODE) {
    8000408c:	fd7c19e3          	bne	s8,s7,8000405e <vma_writeback_and_unmap+0x5c>
    80004090:	018cb783          	ld	a5,24(s9)
    80004094:	d7e9                	beqz	a5,8000405e <vma_writeback_and_unmap+0x5c>
    80004096:	4398                	lw	a4,0(a5)
    80004098:	4789                	li	a5,2
    8000409a:	fcf712e3          	bne	a4,a5,8000405e <vma_writeback_and_unmap+0x5c>
    8000409e:	e86a                	sd	s10,16(sp)
    800040a0:	e46e                	sd	s11,8(sp)
        uint64 off_in_map = (a - v->start);
    800040a2:	000cb783          	ld	a5,0(s9)
    800040a6:	40f907b3          	sub	a5,s2,a5
        uint file_off = v->off + off_in_map;
    800040aa:	020cad03          	lw	s10,32(s9)
    800040ae:	00fd0d3b          	addw	s10,s10,a5
    800040b2:	000d0d9b          	sext.w	s11,s10
        begin_op();
    800040b6:	93aff0ef          	jal	800031f0 <begin_op>
        ilock(v->f->ip);
    800040ba:	018cb783          	ld	a5,24(s9)
    800040be:	6f88                	ld	a0,24(a5)
    800040c0:	f46fe0ef          	jal	80002806 <ilock>
        uint fsize = v->f->ip->size;
    800040c4:	018cb783          	ld	a5,24(s9)
    800040c8:	6f88                	ld	a0,24(a5)
    800040ca:	457c                	lw	a5,76(a0)
        if (file_off < fsize) {
    800040cc:	f8fdf0e3          	bgeu	s11,a5,8000404c <vma_writeback_and_unmap+0x4a>
          uint rem = fsize - file_off;
    800040d0:	41a787bb          	subw	a5,a5,s10
          n = rem > PGSIZE ? PGSIZE : rem;
    800040d4:	0007869b          	sext.w	a3,a5
    800040d8:	6705                	lui	a4,0x1
    800040da:	f6d772e3          	bgeu	a4,a3,8000403e <vma_writeback_and_unmap+0x3c>
    800040de:	6785                	lui	a5,0x1
    800040e0:	bfb9                	j	8000403e <vma_writeback_and_unmap+0x3c>
    800040e2:	64e6                	ld	s1,88(sp)
    800040e4:	6946                	ld	s2,80(sp)
    800040e6:	69a6                	ld	s3,72(sp)
    800040e8:	7ae2                	ld	s5,56(sp)
    800040ea:	7b42                	ld	s6,48(sp)
    800040ec:	7ba2                	ld	s7,40(sp)
    800040ee:	6ce2                	ld	s9,24(sp)
}
    800040f0:	4501                	li	a0,0
    800040f2:	70a6                	ld	ra,104(sp)
    800040f4:	7406                	ld	s0,96(sp)
    800040f6:	6a06                	ld	s4,64(sp)
    800040f8:	7c02                	ld	s8,32(sp)
    800040fa:	6165                	addi	sp,sp,112
    800040fc:	8082                	ret

00000000800040fe <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    800040fe:	715d                	addi	sp,sp,-80
    80004100:	e486                	sd	ra,72(sp)
    80004102:	e0a2                	sd	s0,64(sp)
    80004104:	fc26                	sd	s1,56(sp)
    80004106:	f84a                	sd	s2,48(sp)
    80004108:	f44e                	sd	s3,40(sp)
    8000410a:	ec56                	sd	s5,24(sp)
    8000410c:	e85a                	sd	s6,16(sp)
    8000410e:	0880                	addi	s0,sp,80
    80004110:	8b2e                	mv	s6,a1
    80004112:	89b2                	mv	s3,a2
    80004114:	8936                	mv	s2,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004116:	fb040593          	addi	a1,s0,-80
    8000411a:	f1dfe0ef          	jal	80003036 <nameiparent>
    8000411e:	84aa                	mv	s1,a0
    80004120:	10050a63          	beqz	a0,80004234 <create+0x136>
    return 0;

  ilock(dp);
    80004124:	ee2fe0ef          	jal	80002806 <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004128:	4601                	li	a2,0
    8000412a:	fb040593          	addi	a1,s0,-80
    8000412e:	8526                	mv	a0,s1
    80004130:	c87fe0ef          	jal	80002db6 <dirlookup>
    80004134:	8aaa                	mv	s5,a0
    80004136:	c129                	beqz	a0,80004178 <create+0x7a>
    iunlockput(dp);
    80004138:	8526                	mv	a0,s1
    8000413a:	8d7fe0ef          	jal	80002a10 <iunlockput>
    ilock(ip);
    8000413e:	8556                	mv	a0,s5
    80004140:	ec6fe0ef          	jal	80002806 <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004144:	4789                	li	a5,2
    80004146:	02fb1463          	bne	s6,a5,8000416e <create+0x70>
    8000414a:	044ad783          	lhu	a5,68(s5)
    8000414e:	37f9                	addiw	a5,a5,-2 # ffe <_entry-0x7ffff002>
    80004150:	17c2                	slli	a5,a5,0x30
    80004152:	93c1                	srli	a5,a5,0x30
    80004154:	4705                	li	a4,1
    80004156:	00f76c63          	bltu	a4,a5,8000416e <create+0x70>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    8000415a:	8556                	mv	a0,s5
    8000415c:	60a6                	ld	ra,72(sp)
    8000415e:	6406                	ld	s0,64(sp)
    80004160:	74e2                	ld	s1,56(sp)
    80004162:	7942                	ld	s2,48(sp)
    80004164:	79a2                	ld	s3,40(sp)
    80004166:	6ae2                	ld	s5,24(sp)
    80004168:	6b42                	ld	s6,16(sp)
    8000416a:	6161                	addi	sp,sp,80
    8000416c:	8082                	ret
    iunlockput(ip);
    8000416e:	8556                	mv	a0,s5
    80004170:	8a1fe0ef          	jal	80002a10 <iunlockput>
    return 0;
    80004174:	4a81                	li	s5,0
    80004176:	b7d5                	j	8000415a <create+0x5c>
    80004178:	f052                	sd	s4,32(sp)
  if((ip = ialloc(dp->dev, type)) == 0){
    8000417a:	85da                	mv	a1,s6
    8000417c:	4088                	lw	a0,0(s1)
    8000417e:	d18fe0ef          	jal	80002696 <ialloc>
    80004182:	8a2a                	mv	s4,a0
    80004184:	cd15                	beqz	a0,800041c0 <create+0xc2>
  ilock(ip);
    80004186:	e80fe0ef          	jal	80002806 <ilock>
  ip->major = major;
    8000418a:	053a1323          	sh	s3,70(s4)
  ip->minor = minor;
    8000418e:	052a1423          	sh	s2,72(s4)
  ip->nlink = 1;
    80004192:	4905                	li	s2,1
    80004194:	052a1523          	sh	s2,74(s4)
  iupdate(ip);
    80004198:	8552                	mv	a0,s4
    8000419a:	db8fe0ef          	jal	80002752 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    8000419e:	032b0763          	beq	s6,s2,800041cc <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    800041a2:	004a2603          	lw	a2,4(s4)
    800041a6:	fb040593          	addi	a1,s0,-80
    800041aa:	8526                	mv	a0,s1
    800041ac:	dd7fe0ef          	jal	80002f82 <dirlink>
    800041b0:	06054563          	bltz	a0,8000421a <create+0x11c>
  iunlockput(dp);
    800041b4:	8526                	mv	a0,s1
    800041b6:	85bfe0ef          	jal	80002a10 <iunlockput>
  return ip;
    800041ba:	8ad2                	mv	s5,s4
    800041bc:	7a02                	ld	s4,32(sp)
    800041be:	bf71                	j	8000415a <create+0x5c>
    iunlockput(dp);
    800041c0:	8526                	mv	a0,s1
    800041c2:	84ffe0ef          	jal	80002a10 <iunlockput>
    return 0;
    800041c6:	8ad2                	mv	s5,s4
    800041c8:	7a02                	ld	s4,32(sp)
    800041ca:	bf41                	j	8000415a <create+0x5c>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    800041cc:	004a2603          	lw	a2,4(s4)
    800041d0:	00003597          	auipc	a1,0x3
    800041d4:	39058593          	addi	a1,a1,912 # 80007560 <etext+0x560>
    800041d8:	8552                	mv	a0,s4
    800041da:	da9fe0ef          	jal	80002f82 <dirlink>
    800041de:	02054e63          	bltz	a0,8000421a <create+0x11c>
    800041e2:	40d0                	lw	a2,4(s1)
    800041e4:	00003597          	auipc	a1,0x3
    800041e8:	38458593          	addi	a1,a1,900 # 80007568 <etext+0x568>
    800041ec:	8552                	mv	a0,s4
    800041ee:	d95fe0ef          	jal	80002f82 <dirlink>
    800041f2:	02054463          	bltz	a0,8000421a <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    800041f6:	004a2603          	lw	a2,4(s4)
    800041fa:	fb040593          	addi	a1,s0,-80
    800041fe:	8526                	mv	a0,s1
    80004200:	d83fe0ef          	jal	80002f82 <dirlink>
    80004204:	00054b63          	bltz	a0,8000421a <create+0x11c>
    dp->nlink++;  // for ".."
    80004208:	04a4d783          	lhu	a5,74(s1)
    8000420c:	2785                	addiw	a5,a5,1
    8000420e:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004212:	8526                	mv	a0,s1
    80004214:	d3efe0ef          	jal	80002752 <iupdate>
    80004218:	bf71                	j	800041b4 <create+0xb6>
  ip->nlink = 0;
    8000421a:	040a1523          	sh	zero,74(s4)
  iupdate(ip);
    8000421e:	8552                	mv	a0,s4
    80004220:	d32fe0ef          	jal	80002752 <iupdate>
  iunlockput(ip);
    80004224:	8552                	mv	a0,s4
    80004226:	feafe0ef          	jal	80002a10 <iunlockput>
  iunlockput(dp);
    8000422a:	8526                	mv	a0,s1
    8000422c:	fe4fe0ef          	jal	80002a10 <iunlockput>
  return 0;
    80004230:	7a02                	ld	s4,32(sp)
    80004232:	b725                	j	8000415a <create+0x5c>
    return 0;
    80004234:	8aaa                	mv	s5,a0
    80004236:	b715                	j	8000415a <create+0x5c>

0000000080004238 <sys_mmap>:
{
    80004238:	715d                	addi	sp,sp,-80
    8000423a:	e486                	sd	ra,72(sp)
    8000423c:	e0a2                	sd	s0,64(sp)
    8000423e:	fc26                	sd	s1,56(sp)
    80004240:	f84a                	sd	s2,48(sp)
    80004242:	0880                	addi	s0,sp,80
  struct proc *p = myproc();
    80004244:	c49fc0ef          	jal	80000e8c <myproc>
    80004248:	892a                	mv	s2,a0
  argaddr(0, &uaddr);
    8000424a:	fd840593          	addi	a1,s0,-40
    8000424e:	4501                	li	a0,0
    80004250:	bddfd0ef          	jal	80001e2c <argaddr>
  argaddr(1, (uint64 *)&length);
    80004254:	fd040593          	addi	a1,s0,-48
    80004258:	4505                	li	a0,1
    8000425a:	bd3fd0ef          	jal	80001e2c <argaddr>
  argint(2, &prot);
    8000425e:	fcc40593          	addi	a1,s0,-52
    80004262:	4509                	li	a0,2
    80004264:	badfd0ef          	jal	80001e10 <argint>
  argint(3, &flags);
    80004268:	fc840593          	addi	a1,s0,-56
    8000426c:	450d                	li	a0,3
    8000426e:	ba3fd0ef          	jal	80001e10 <argint>
  argint(4, &fd);
    80004272:	fc440593          	addi	a1,s0,-60
    80004276:	4511                	li	a0,4
    80004278:	b99fd0ef          	jal	80001e10 <argint>
  argaddr(5, (uint64 *)&off);
    8000427c:	fb840593          	addi	a1,s0,-72
    80004280:	4515                	li	a0,5
    80004282:	babfd0ef          	jal	80001e2c <argaddr>
  if (length == 0)
    80004286:	fd043783          	ld	a5,-48(s0)
    return (uint64)-1;
    8000428a:	54fd                	li	s1,-1
  if (length == 0)
    8000428c:	12078a63          	beqz	a5,800043c0 <sys_mmap+0x188>
  if (off % PGSIZE)
    80004290:	fb843703          	ld	a4,-72(s0)
    80004294:	1752                	slli	a4,a4,0x34
    80004296:	12071563          	bnez	a4,800043c0 <sys_mmap+0x188>
  length = PGROUNDUP(length);
    8000429a:	6705                	lui	a4,0x1
    8000429c:	177d                	addi	a4,a4,-1 # fff <_entry-0x7ffff001>
    8000429e:	97ba                	add	a5,a5,a4
    800042a0:	777d                	lui	a4,0xfffff
    800042a2:	8ff9                	and	a5,a5,a4
    800042a4:	fcf43823          	sd	a5,-48(s0)
  if (argfd(4, 0, &f) < 0)
    800042a8:	fb040613          	addi	a2,s0,-80
    800042ac:	4581                	li	a1,0
    800042ae:	4511                	li	a0,4
    800042b0:	cfbff0ef          	jal	80003faa <argfd>
    800042b4:	10054d63          	bltz	a0,800043ce <sys_mmap+0x196>
  if ((flags & MAP_SHARED) && (prot & PROT_WRITE) && !f->writable)
    800042b8:	fc842803          	lw	a6,-56(s0)
    800042bc:	00187793          	andi	a5,a6,1
    800042c0:	cb91                	beqz	a5,800042d4 <sys_mmap+0x9c>
    800042c2:	fcc42783          	lw	a5,-52(s0)
    800042c6:	8b89                	andi	a5,a5,2
    800042c8:	c791                	beqz	a5,800042d4 <sys_mmap+0x9c>
    800042ca:	fb043783          	ld	a5,-80(s0)
    800042ce:	0097c783          	lbu	a5,9(a5)
    800042d2:	c7fd                	beqz	a5,800043c0 <sys_mmap+0x188>
  uint64 addr = uaddr;
    800042d4:	fd843483          	ld	s1,-40(s0)
  if (addr == 0) {
    800042d8:	cc89                	beqz	s1,800042f2 <sys_mmap+0xba>
    if (addr % PGSIZE)
    800042da:	03449793          	slli	a5,s1,0x34
    800042de:	0e079e63          	bnez	a5,800043da <sys_mmap+0x1a2>
  uint64 e0 = a0 + l0;
    800042e2:	fd043583          	ld	a1,-48(s0)
    800042e6:	95a6                	add	a1,a1,s1
    800042e8:	16890793          	addi	a5,s2,360
    800042ec:	3e890613          	addi	a2,s2,1000
    800042f0:	a89d                	j	80004366 <sys_mmap+0x12e>
    addr = find_free_range(p, base, length);
    800042f2:	fd043503          	ld	a0,-48(s0)
      return (uint64)-1;
    800042f6:	54fd                	li	s1,-1
  if (length == 0)
    800042f8:	c561                	beqz	a0,800043c0 <sys_mmap+0x188>
    uint64 base = PGROUNDUP(p->sz);
    800042fa:	04893483          	ld	s1,72(s2)
    800042fe:	6785                	lui	a5,0x1
    80004300:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80004302:	94be                	add	s1,s1,a5
    80004304:	77fd                	lui	a5,0xfffff
    80004306:	8cfd                	and	s1,s1,a5
    80004308:	3e890613          	addi	a2,s2,1000
    if (addr + length >= MAXVA)
    8000430c:	58fd                	li	a7,-1
    8000430e:	01a8d893          	srli	a7,a7,0x1a
    80004312:	a01d                	j	80004338 <sys_mmap+0x100>
    for (int i = 0; i < MAXVMA; i++) {
    80004314:	02878793          	addi	a5,a5,40 # fffffffffffff028 <end+0xffffffff7ffd1a10>
    80004318:	02c78563          	beq	a5,a2,80004342 <sys_mmap+0x10a>
      if (!p->vmas[i].used) continue;
    8000431c:	53d8                	lw	a4,36(a5)
    8000431e:	db7d                	beqz	a4,80004314 <sys_mmap+0xdc>
      uint64 s = p->vmas[i].start;
    80004320:	6398                	ld	a4,0(a5)
  return !(e0 <= a1 || e1 <= a0);
    80004322:	feb779e3          	bgeu	a4,a1,80004314 <sys_mmap+0xdc>
      uint64 e = s + p->vmas[i].length;
    80004326:	6794                	ld	a3,8(a5)
    80004328:	9736                	add	a4,a4,a3
      if (range_overlap(addr, length, s, e - s)) {
    8000432a:	fee4f5e3          	bgeu	s1,a4,80004314 <sys_mmap+0xdc>
    if (addr + length >= MAXVA)
    8000432e:	00e507b3          	add	a5,a0,a4
    80004332:	0af8e063          	bltu	a7,a5,800043d2 <sys_mmap+0x19a>
    80004336:	84ba                	mv	s1,a4
    for (int i = 0; i < MAXVMA; i++) {
    80004338:	16890793          	addi	a5,s2,360
  uint64 e0 = a0 + l0;
    8000433c:	009505b3          	add	a1,a0,s1
    80004340:	bff1                	j	8000431c <sys_mmap+0xe4>
    if (addr == 0)
    80004342:	c8d1                	beqz	s1,800043d6 <sys_mmap+0x19e>
  for (int i = 0; i < MAXVMA; i++) {
    80004344:	18c90713          	addi	a4,s2,396
    80004348:	4781                	li	a5,0
    8000434a:	4641                	li	a2,16
    if (!p->vmas[i].used)
    8000434c:	4314                	lw	a3,0(a4)
    8000434e:	c69d                	beqz	a3,8000437c <sys_mmap+0x144>
  for (int i = 0; i < MAXVMA; i++) {
    80004350:	2785                	addiw	a5,a5,1
    80004352:	02870713          	addi	a4,a4,40 # fffffffffffff028 <end+0xffffffff7ffd1a10>
    80004356:	fec79be3          	bne	a5,a2,8000434c <sys_mmap+0x114>
    return (uint64)-1;
    8000435a:	54fd                	li	s1,-1
    8000435c:	a095                	j	800043c0 <sys_mmap+0x188>
    for (int i = 0; i < MAXVMA; i++) {
    8000435e:	02878793          	addi	a5,a5,40
    80004362:	fec781e3          	beq	a5,a2,80004344 <sys_mmap+0x10c>
      if (!p->vmas[i].used) continue;
    80004366:	53d8                	lw	a4,36(a5)
    80004368:	db7d                	beqz	a4,8000435e <sys_mmap+0x126>
      if (range_overlap(addr, length, p->vmas[i].start, p->vmas[i].length))
    8000436a:	6398                	ld	a4,0(a5)
  return !(e0 <= a1 || e1 <= a0);
    8000436c:	feb779e3          	bgeu	a4,a1,8000435e <sys_mmap+0x126>
  uint64 e1 = a1 + l1;
    80004370:	6794                	ld	a3,8(a5)
    80004372:	9736                	add	a4,a4,a3
      if (range_overlap(addr, length, p->vmas[i].start, p->vmas[i].length))
    80004374:	fee4f5e3          	bgeu	s1,a4,8000435e <sys_mmap+0x126>
        return (uint64)-1;
    80004378:	54fd                	li	s1,-1
    8000437a:	a099                	j	800043c0 <sys_mmap+0x188>
      return &p->vmas[i];
    8000437c:	00279713          	slli	a4,a5,0x2
    80004380:	97ba                	add	a5,a5,a4
    80004382:	078e                	slli	a5,a5,0x3
    80004384:	16878793          	addi	a5,a5,360
    80004388:	993e                	add	s2,s2,a5
  if (v == 0)
    8000438a:	04090a63          	beqz	s2,800043de <sys_mmap+0x1a6>
  v->start = addr;
    8000438e:	00993023          	sd	s1,0(s2)
  v->length = length;
    80004392:	fd043783          	ld	a5,-48(s0)
    80004396:	00f93423          	sd	a5,8(s2)
  v->prot = prot;
    8000439a:	fcc42783          	lw	a5,-52(s0)
    8000439e:	00f92823          	sw	a5,16(s2)
  v->flags = flags;
    800043a2:	01092a23          	sw	a6,20(s2)
  v->f = filedup(f);
    800043a6:	fb043503          	ld	a0,-80(s0)
    800043aa:	a0cff0ef          	jal	800035b6 <filedup>
    800043ae:	00a93c23          	sd	a0,24(s2)
  v->off = off;
    800043b2:	fb843783          	ld	a5,-72(s0)
    800043b6:	02f92023          	sw	a5,32(s2)
  v->used = 1;
    800043ba:	4785                	li	a5,1
    800043bc:	02f92223          	sw	a5,36(s2)
}
    800043c0:	8526                	mv	a0,s1
    800043c2:	60a6                	ld	ra,72(sp)
    800043c4:	6406                	ld	s0,64(sp)
    800043c6:	74e2                	ld	s1,56(sp)
    800043c8:	7942                	ld	s2,48(sp)
    800043ca:	6161                	addi	sp,sp,80
    800043cc:	8082                	ret
    return (uint64)-1;
    800043ce:	54fd                	li	s1,-1
    800043d0:	bfc5                	j	800043c0 <sys_mmap+0x188>
      return (uint64)-1;
    800043d2:	54fd                	li	s1,-1
    800043d4:	b7f5                	j	800043c0 <sys_mmap+0x188>
    800043d6:	54fd                	li	s1,-1
    800043d8:	b7e5                	j	800043c0 <sys_mmap+0x188>
      return (uint64)-1;
    800043da:	54fd                	li	s1,-1
    800043dc:	b7d5                	j	800043c0 <sys_mmap+0x188>
    return (uint64)-1;
    800043de:	54fd                	li	s1,-1
    800043e0:	b7c5                	j	800043c0 <sys_mmap+0x188>

00000000800043e2 <sys_munmap>:
{
    800043e2:	7139                	addi	sp,sp,-64
    800043e4:	fc06                	sd	ra,56(sp)
    800043e6:	f822                	sd	s0,48(sp)
    800043e8:	f04a                	sd	s2,32(sp)
    800043ea:	ec4e                	sd	s3,24(sp)
    800043ec:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    800043ee:	a9ffc0ef          	jal	80000e8c <myproc>
    800043f2:	892a                	mv	s2,a0
  argaddr(0, &uaddr);
    800043f4:	fc840593          	addi	a1,s0,-56
    800043f8:	4501                	li	a0,0
    800043fa:	a33fd0ef          	jal	80001e2c <argaddr>
  argaddr(1, (uint64 *)&length);
    800043fe:	fc040593          	addi	a1,s0,-64
    80004402:	4505                	li	a0,1
    80004404:	a29fd0ef          	jal	80001e2c <argaddr>
  if (length == 0)
    80004408:	fc043683          	ld	a3,-64(s0)
    return -1;
    8000440c:	59fd                	li	s3,-1
  if (length == 0)
    8000440e:	c2d1                	beqz	a3,80004492 <sys_munmap+0xb0>
  if (uaddr % PGSIZE)
    80004410:	fc843603          	ld	a2,-56(s0)
    80004414:	03461793          	slli	a5,a2,0x34
    80004418:	0347d993          	srli	s3,a5,0x34
    8000441c:	efc5                	bnez	a5,800044d4 <sys_munmap+0xf2>
  length = PGROUNDUP(length);
    8000441e:	6785                	lui	a5,0x1
    80004420:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80004422:	96be                	add	a3,a3,a5
    80004424:	77fd                	lui	a5,0xfffff
    80004426:	8efd                	and	a3,a3,a5
    80004428:	fcd43023          	sd	a3,-64(s0)
  for (int i = 0; i < MAXVMA; i++) {
    8000442c:	16890793          	addi	a5,s2,360
    80004430:	4701                	li	a4,0
    if (addr >= start && addr + len <= end)
    80004432:	00d60333          	add	t1,a2,a3
  for (int i = 0; i < MAXVMA; i++) {
    80004436:	48c1                	li	a7,16
    80004438:	a031                	j	80004444 <sys_munmap+0x62>
    8000443a:	2705                	addiw	a4,a4,1
    8000443c:	02878793          	addi	a5,a5,40 # fffffffffffff028 <end+0xffffffff7ffd1a10>
    80004440:	05170863          	beq	a4,a7,80004490 <sys_munmap+0xae>
    if (!p->vmas[i].used) continue;
    80004444:	53cc                	lw	a1,36(a5)
    80004446:	d9f5                	beqz	a1,8000443a <sys_munmap+0x58>
    uint64 start = p->vmas[i].start;
    80004448:	638c                	ld	a1,0(a5)
    if (addr >= start && addr + len <= end)
    8000444a:	feb668e3          	bltu	a2,a1,8000443a <sys_munmap+0x58>
    uint64 end = start + p->vmas[i].length;
    8000444e:	6788                	ld	a0,8(a5)
    80004450:	95aa                	add	a1,a1,a0
    if (addr >= start && addr + len <= end)
    80004452:	fe65e4e3          	bltu	a1,t1,8000443a <sys_munmap+0x58>
    80004456:	f426                	sd	s1,40(sp)
      return &p->vmas[i];
    80004458:	00271493          	slli	s1,a4,0x2
    8000445c:	94ba                	add	s1,s1,a4
    8000445e:	048e                	slli	s1,s1,0x3
    80004460:	16848493          	addi	s1,s1,360
    80004464:	94ca                	add	s1,s1,s2
  if (v == 0)
    80004466:	c8ad                	beqz	s1,800044d8 <sys_munmap+0xf6>
  vma_writeback_and_unmap(p, v, uaddr, length);
    80004468:	85a6                	mv	a1,s1
    8000446a:	854a                	mv	a0,s2
    8000446c:	b97ff0ef          	jal	80004002 <vma_writeback_and_unmap>
  if (uaddr == v->start && length == v->length) {
    80004470:	609c                	ld	a5,0(s1)
    80004472:	fc843703          	ld	a4,-56(s0)
    80004476:	02e78563          	beq	a5,a4,800044a0 <sys_munmap+0xbe>
  } else if (uaddr + length == v->start + v->length) {
    8000447a:	fc043603          	ld	a2,-64(s0)
    8000447e:	6494                	ld	a3,8(s1)
    80004480:	9732                	add	a4,a4,a2
    80004482:	97b6                	add	a5,a5,a3
    80004484:	04f71d63          	bne	a4,a5,800044de <sys_munmap+0xfc>
    v->length -= length;
    80004488:	8e91                	sub	a3,a3,a2
    8000448a:	e494                	sd	a3,8(s1)
    8000448c:	74a2                	ld	s1,40(sp)
    8000448e:	a011                	j	80004492 <sys_munmap+0xb0>
    return -1;
    80004490:	59fd                	li	s3,-1
}
    80004492:	854e                	mv	a0,s3
    80004494:	70e2                	ld	ra,56(sp)
    80004496:	7442                	ld	s0,48(sp)
    80004498:	7902                	ld	s2,32(sp)
    8000449a:	69e2                	ld	s3,24(sp)
    8000449c:	6121                	addi	sp,sp,64
    8000449e:	8082                	ret
  if (uaddr == v->start && length == v->length) {
    800044a0:	6498                	ld	a4,8(s1)
    800044a2:	fc043683          	ld	a3,-64(s0)
    800044a6:	00d70d63          	beq	a4,a3,800044c0 <sys_munmap+0xde>
    v->start += length;
    800044aa:	97b6                	add	a5,a5,a3
    800044ac:	e09c                	sd	a5,0(s1)
    v->off += length;
    800044ae:	fc043683          	ld	a3,-64(s0)
    800044b2:	509c                	lw	a5,32(s1)
    800044b4:	9fb5                	addw	a5,a5,a3
    800044b6:	d09c                	sw	a5,32(s1)
    v->length -= length;
    800044b8:	8f15                	sub	a4,a4,a3
    800044ba:	e498                	sd	a4,8(s1)
    800044bc:	74a2                	ld	s1,40(sp)
    800044be:	bfd1                	j	80004492 <sys_munmap+0xb0>
    if (v->f) {
    800044c0:	6c88                	ld	a0,24(s1)
    800044c2:	c509                	beqz	a0,800044cc <sys_munmap+0xea>
      fileclose(v->f);
    800044c4:	938ff0ef          	jal	800035fc <fileclose>
      v->f = 0;
    800044c8:	0004bc23          	sd	zero,24(s1)
    v->used = 0;
    800044cc:	0204a223          	sw	zero,36(s1)
    800044d0:	74a2                	ld	s1,40(sp)
    800044d2:	b7c1                	j	80004492 <sys_munmap+0xb0>
    return -1;
    800044d4:	59fd                	li	s3,-1
    800044d6:	bf75                	j	80004492 <sys_munmap+0xb0>
    return -1;
    800044d8:	59fd                	li	s3,-1
    800044da:	74a2                	ld	s1,40(sp)
    800044dc:	bf5d                	j	80004492 <sys_munmap+0xb0>
    return -1;
    800044de:	59fd                	li	s3,-1
    800044e0:	74a2                	ld	s1,40(sp)
    800044e2:	bf45                	j	80004492 <sys_munmap+0xb0>

00000000800044e4 <vma_cleanup>:
{
    800044e4:	7179                	addi	sp,sp,-48
    800044e6:	f406                	sd	ra,40(sp)
    800044e8:	f022                	sd	s0,32(sp)
    800044ea:	ec26                	sd	s1,24(sp)
    800044ec:	e84a                	sd	s2,16(sp)
    800044ee:	e44e                	sd	s3,8(sp)
    800044f0:	e052                	sd	s4,0(sp)
    800044f2:	1800                	addi	s0,sp,48
    800044f4:	8a2a                	mv	s4,a0
  for (int i = 0; i < MAXVMA; i++) {
    800044f6:	16850493          	addi	s1,a0,360
    800044fa:	3e850993          	addi	s3,a0,1000
    800044fe:	a039                	j	8000450c <vma_cleanup+0x28>
    v->used = 0;
    80004500:	02092223          	sw	zero,36(s2)
  for (int i = 0; i < MAXVMA; i++) {
    80004504:	02848493          	addi	s1,s1,40
    80004508:	03348263          	beq	s1,s3,8000452c <vma_cleanup+0x48>
    if (!p->vmas[i].used)
    8000450c:	8926                	mv	s2,s1
    8000450e:	50dc                	lw	a5,36(s1)
    80004510:	dbf5                	beqz	a5,80004504 <vma_cleanup+0x20>
    vma_writeback_and_unmap(p, v, v->start, v->length);
    80004512:	6494                	ld	a3,8(s1)
    80004514:	6090                	ld	a2,0(s1)
    80004516:	85a6                	mv	a1,s1
    80004518:	8552                	mv	a0,s4
    8000451a:	ae9ff0ef          	jal	80004002 <vma_writeback_and_unmap>
    if (v->f) {
    8000451e:	6c88                	ld	a0,24(s1)
    80004520:	d165                	beqz	a0,80004500 <vma_cleanup+0x1c>
      fileclose(v->f);
    80004522:	8daff0ef          	jal	800035fc <fileclose>
      v->f = 0;
    80004526:	0004bc23          	sd	zero,24(s1)
    8000452a:	bfd9                	j	80004500 <vma_cleanup+0x1c>
}
    8000452c:	70a2                	ld	ra,40(sp)
    8000452e:	7402                	ld	s0,32(sp)
    80004530:	64e2                	ld	s1,24(sp)
    80004532:	6942                	ld	s2,16(sp)
    80004534:	69a2                	ld	s3,8(sp)
    80004536:	6a02                	ld	s4,0(sp)
    80004538:	6145                	addi	sp,sp,48
    8000453a:	8082                	ret

000000008000453c <sys_dup>:
{
    8000453c:	7179                	addi	sp,sp,-48
    8000453e:	f406                	sd	ra,40(sp)
    80004540:	f022                	sd	s0,32(sp)
    80004542:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004544:	fd840613          	addi	a2,s0,-40
    80004548:	4581                	li	a1,0
    8000454a:	4501                	li	a0,0
    8000454c:	a5fff0ef          	jal	80003faa <argfd>
    return -1;
    80004550:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004552:	02054363          	bltz	a0,80004578 <sys_dup+0x3c>
    80004556:	ec26                	sd	s1,24(sp)
    80004558:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    8000455a:	fd843903          	ld	s2,-40(s0)
    8000455e:	854a                	mv	a0,s2
    80004560:	a0dff0ef          	jal	80003f6c <fdalloc>
    80004564:	84aa                	mv	s1,a0
    return -1;
    80004566:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004568:	00054d63          	bltz	a0,80004582 <sys_dup+0x46>
  filedup(f);
    8000456c:	854a                	mv	a0,s2
    8000456e:	848ff0ef          	jal	800035b6 <filedup>
  return fd;
    80004572:	87a6                	mv	a5,s1
    80004574:	64e2                	ld	s1,24(sp)
    80004576:	6942                	ld	s2,16(sp)
}
    80004578:	853e                	mv	a0,a5
    8000457a:	70a2                	ld	ra,40(sp)
    8000457c:	7402                	ld	s0,32(sp)
    8000457e:	6145                	addi	sp,sp,48
    80004580:	8082                	ret
    80004582:	64e2                	ld	s1,24(sp)
    80004584:	6942                	ld	s2,16(sp)
    80004586:	bfcd                	j	80004578 <sys_dup+0x3c>

0000000080004588 <sys_read>:
{
    80004588:	7179                	addi	sp,sp,-48
    8000458a:	f406                	sd	ra,40(sp)
    8000458c:	f022                	sd	s0,32(sp)
    8000458e:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004590:	fd840593          	addi	a1,s0,-40
    80004594:	4505                	li	a0,1
    80004596:	897fd0ef          	jal	80001e2c <argaddr>
  argint(2, &n);
    8000459a:	fe440593          	addi	a1,s0,-28
    8000459e:	4509                	li	a0,2
    800045a0:	871fd0ef          	jal	80001e10 <argint>
  if(argfd(0, 0, &f) < 0)
    800045a4:	fe840613          	addi	a2,s0,-24
    800045a8:	4581                	li	a1,0
    800045aa:	4501                	li	a0,0
    800045ac:	9ffff0ef          	jal	80003faa <argfd>
    800045b0:	87aa                	mv	a5,a0
    return -1;
    800045b2:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800045b4:	0007ca63          	bltz	a5,800045c8 <sys_read+0x40>
  return fileread(f, p, n);
    800045b8:	fe442603          	lw	a2,-28(s0)
    800045bc:	fd843583          	ld	a1,-40(s0)
    800045c0:	fe843503          	ld	a0,-24(s0)
    800045c4:	958ff0ef          	jal	8000371c <fileread>
}
    800045c8:	70a2                	ld	ra,40(sp)
    800045ca:	7402                	ld	s0,32(sp)
    800045cc:	6145                	addi	sp,sp,48
    800045ce:	8082                	ret

00000000800045d0 <sys_write>:
{
    800045d0:	7179                	addi	sp,sp,-48
    800045d2:	f406                	sd	ra,40(sp)
    800045d4:	f022                	sd	s0,32(sp)
    800045d6:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    800045d8:	fd840593          	addi	a1,s0,-40
    800045dc:	4505                	li	a0,1
    800045de:	84ffd0ef          	jal	80001e2c <argaddr>
  argint(2, &n);
    800045e2:	fe440593          	addi	a1,s0,-28
    800045e6:	4509                	li	a0,2
    800045e8:	829fd0ef          	jal	80001e10 <argint>
  if(argfd(0, 0, &f) < 0)
    800045ec:	fe840613          	addi	a2,s0,-24
    800045f0:	4581                	li	a1,0
    800045f2:	4501                	li	a0,0
    800045f4:	9b7ff0ef          	jal	80003faa <argfd>
    800045f8:	87aa                	mv	a5,a0
    return -1;
    800045fa:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    800045fc:	0007ca63          	bltz	a5,80004610 <sys_write+0x40>
  return filewrite(f, p, n);
    80004600:	fe442603          	lw	a2,-28(s0)
    80004604:	fd843583          	ld	a1,-40(s0)
    80004608:	fe843503          	ld	a0,-24(s0)
    8000460c:	9ceff0ef          	jal	800037da <filewrite>
}
    80004610:	70a2                	ld	ra,40(sp)
    80004612:	7402                	ld	s0,32(sp)
    80004614:	6145                	addi	sp,sp,48
    80004616:	8082                	ret

0000000080004618 <sys_close>:
{
    80004618:	1101                	addi	sp,sp,-32
    8000461a:	ec06                	sd	ra,24(sp)
    8000461c:	e822                	sd	s0,16(sp)
    8000461e:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004620:	fe040613          	addi	a2,s0,-32
    80004624:	fec40593          	addi	a1,s0,-20
    80004628:	4501                	li	a0,0
    8000462a:	981ff0ef          	jal	80003faa <argfd>
    return -1;
    8000462e:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004630:	02054063          	bltz	a0,80004650 <sys_close+0x38>
  myproc()->ofile[fd] = 0;
    80004634:	859fc0ef          	jal	80000e8c <myproc>
    80004638:	fec42783          	lw	a5,-20(s0)
    8000463c:	07e9                	addi	a5,a5,26
    8000463e:	078e                	slli	a5,a5,0x3
    80004640:	953e                	add	a0,a0,a5
    80004642:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004646:	fe043503          	ld	a0,-32(s0)
    8000464a:	fb3fe0ef          	jal	800035fc <fileclose>
  return 0;
    8000464e:	4781                	li	a5,0
}
    80004650:	853e                	mv	a0,a5
    80004652:	60e2                	ld	ra,24(sp)
    80004654:	6442                	ld	s0,16(sp)
    80004656:	6105                	addi	sp,sp,32
    80004658:	8082                	ret

000000008000465a <sys_fstat>:
{
    8000465a:	1101                	addi	sp,sp,-32
    8000465c:	ec06                	sd	ra,24(sp)
    8000465e:	e822                	sd	s0,16(sp)
    80004660:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004662:	fe040593          	addi	a1,s0,-32
    80004666:	4505                	li	a0,1
    80004668:	fc4fd0ef          	jal	80001e2c <argaddr>
  if(argfd(0, 0, &f) < 0)
    8000466c:	fe840613          	addi	a2,s0,-24
    80004670:	4581                	li	a1,0
    80004672:	4501                	li	a0,0
    80004674:	937ff0ef          	jal	80003faa <argfd>
    80004678:	87aa                	mv	a5,a0
    return -1;
    8000467a:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    8000467c:	0007c863          	bltz	a5,8000468c <sys_fstat+0x32>
  return filestat(f, st);
    80004680:	fe043583          	ld	a1,-32(s0)
    80004684:	fe843503          	ld	a0,-24(s0)
    80004688:	836ff0ef          	jal	800036be <filestat>
}
    8000468c:	60e2                	ld	ra,24(sp)
    8000468e:	6442                	ld	s0,16(sp)
    80004690:	6105                	addi	sp,sp,32
    80004692:	8082                	ret

0000000080004694 <sys_link>:
{
    80004694:	7169                	addi	sp,sp,-304
    80004696:	f606                	sd	ra,296(sp)
    80004698:	f222                	sd	s0,288(sp)
    8000469a:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    8000469c:	08000613          	li	a2,128
    800046a0:	ed040593          	addi	a1,s0,-304
    800046a4:	4501                	li	a0,0
    800046a6:	fa2fd0ef          	jal	80001e48 <argstr>
    return -1;
    800046aa:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800046ac:	0c054e63          	bltz	a0,80004788 <sys_link+0xf4>
    800046b0:	08000613          	li	a2,128
    800046b4:	f5040593          	addi	a1,s0,-176
    800046b8:	4505                	li	a0,1
    800046ba:	f8efd0ef          	jal	80001e48 <argstr>
    return -1;
    800046be:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    800046c0:	0c054463          	bltz	a0,80004788 <sys_link+0xf4>
    800046c4:	ee26                	sd	s1,280(sp)
  begin_op();
    800046c6:	b2bfe0ef          	jal	800031f0 <begin_op>
  if((ip = namei(old)) == 0){
    800046ca:	ed040513          	addi	a0,s0,-304
    800046ce:	94ffe0ef          	jal	8000301c <namei>
    800046d2:	84aa                	mv	s1,a0
    800046d4:	c53d                	beqz	a0,80004742 <sys_link+0xae>
  ilock(ip);
    800046d6:	930fe0ef          	jal	80002806 <ilock>
  if(ip->type == T_DIR){
    800046da:	04449703          	lh	a4,68(s1)
    800046de:	4785                	li	a5,1
    800046e0:	06f70663          	beq	a4,a5,8000474c <sys_link+0xb8>
    800046e4:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    800046e6:	04a4d783          	lhu	a5,74(s1)
    800046ea:	2785                	addiw	a5,a5,1
    800046ec:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    800046f0:	8526                	mv	a0,s1
    800046f2:	860fe0ef          	jal	80002752 <iupdate>
  iunlock(ip);
    800046f6:	8526                	mv	a0,s1
    800046f8:	9bcfe0ef          	jal	800028b4 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    800046fc:	fd040593          	addi	a1,s0,-48
    80004700:	f5040513          	addi	a0,s0,-176
    80004704:	933fe0ef          	jal	80003036 <nameiparent>
    80004708:	892a                	mv	s2,a0
    8000470a:	cd21                	beqz	a0,80004762 <sys_link+0xce>
  ilock(dp);
    8000470c:	8fafe0ef          	jal	80002806 <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004710:	00092703          	lw	a4,0(s2)
    80004714:	409c                	lw	a5,0(s1)
    80004716:	04f71363          	bne	a4,a5,8000475c <sys_link+0xc8>
    8000471a:	40d0                	lw	a2,4(s1)
    8000471c:	fd040593          	addi	a1,s0,-48
    80004720:	854a                	mv	a0,s2
    80004722:	861fe0ef          	jal	80002f82 <dirlink>
    80004726:	02054b63          	bltz	a0,8000475c <sys_link+0xc8>
  iunlockput(dp);
    8000472a:	854a                	mv	a0,s2
    8000472c:	ae4fe0ef          	jal	80002a10 <iunlockput>
  iput(ip);
    80004730:	8526                	mv	a0,s1
    80004732:	a56fe0ef          	jal	80002988 <iput>
  end_op();
    80004736:	b25fe0ef          	jal	8000325a <end_op>
  return 0;
    8000473a:	4781                	li	a5,0
    8000473c:	64f2                	ld	s1,280(sp)
    8000473e:	6952                	ld	s2,272(sp)
    80004740:	a0a1                	j	80004788 <sys_link+0xf4>
    end_op();
    80004742:	b19fe0ef          	jal	8000325a <end_op>
    return -1;
    80004746:	57fd                	li	a5,-1
    80004748:	64f2                	ld	s1,280(sp)
    8000474a:	a83d                	j	80004788 <sys_link+0xf4>
    iunlockput(ip);
    8000474c:	8526                	mv	a0,s1
    8000474e:	ac2fe0ef          	jal	80002a10 <iunlockput>
    end_op();
    80004752:	b09fe0ef          	jal	8000325a <end_op>
    return -1;
    80004756:	57fd                	li	a5,-1
    80004758:	64f2                	ld	s1,280(sp)
    8000475a:	a03d                	j	80004788 <sys_link+0xf4>
    iunlockput(dp);
    8000475c:	854a                	mv	a0,s2
    8000475e:	ab2fe0ef          	jal	80002a10 <iunlockput>
  ilock(ip);
    80004762:	8526                	mv	a0,s1
    80004764:	8a2fe0ef          	jal	80002806 <ilock>
  ip->nlink--;
    80004768:	04a4d783          	lhu	a5,74(s1)
    8000476c:	37fd                	addiw	a5,a5,-1
    8000476e:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004772:	8526                	mv	a0,s1
    80004774:	fdffd0ef          	jal	80002752 <iupdate>
  iunlockput(ip);
    80004778:	8526                	mv	a0,s1
    8000477a:	a96fe0ef          	jal	80002a10 <iunlockput>
  end_op();
    8000477e:	addfe0ef          	jal	8000325a <end_op>
  return -1;
    80004782:	57fd                	li	a5,-1
    80004784:	64f2                	ld	s1,280(sp)
    80004786:	6952                	ld	s2,272(sp)
}
    80004788:	853e                	mv	a0,a5
    8000478a:	70b2                	ld	ra,296(sp)
    8000478c:	7412                	ld	s0,288(sp)
    8000478e:	6155                	addi	sp,sp,304
    80004790:	8082                	ret

0000000080004792 <sys_unlink>:
{
    80004792:	7151                	addi	sp,sp,-240
    80004794:	f586                	sd	ra,232(sp)
    80004796:	f1a2                	sd	s0,224(sp)
    80004798:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    8000479a:	08000613          	li	a2,128
    8000479e:	f3040593          	addi	a1,s0,-208
    800047a2:	4501                	li	a0,0
    800047a4:	ea4fd0ef          	jal	80001e48 <argstr>
    800047a8:	16054063          	bltz	a0,80004908 <sys_unlink+0x176>
    800047ac:	eda6                	sd	s1,216(sp)
  begin_op();
    800047ae:	a43fe0ef          	jal	800031f0 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    800047b2:	fb040593          	addi	a1,s0,-80
    800047b6:	f3040513          	addi	a0,s0,-208
    800047ba:	87dfe0ef          	jal	80003036 <nameiparent>
    800047be:	84aa                	mv	s1,a0
    800047c0:	c945                	beqz	a0,80004870 <sys_unlink+0xde>
  ilock(dp);
    800047c2:	844fe0ef          	jal	80002806 <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    800047c6:	00003597          	auipc	a1,0x3
    800047ca:	d9a58593          	addi	a1,a1,-614 # 80007560 <etext+0x560>
    800047ce:	fb040513          	addi	a0,s0,-80
    800047d2:	dcefe0ef          	jal	80002da0 <namecmp>
    800047d6:	10050e63          	beqz	a0,800048f2 <sys_unlink+0x160>
    800047da:	00003597          	auipc	a1,0x3
    800047de:	d8e58593          	addi	a1,a1,-626 # 80007568 <etext+0x568>
    800047e2:	fb040513          	addi	a0,s0,-80
    800047e6:	dbafe0ef          	jal	80002da0 <namecmp>
    800047ea:	10050463          	beqz	a0,800048f2 <sys_unlink+0x160>
    800047ee:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    800047f0:	f2c40613          	addi	a2,s0,-212
    800047f4:	fb040593          	addi	a1,s0,-80
    800047f8:	8526                	mv	a0,s1
    800047fa:	dbcfe0ef          	jal	80002db6 <dirlookup>
    800047fe:	892a                	mv	s2,a0
    80004800:	0e050863          	beqz	a0,800048f0 <sys_unlink+0x15e>
  ilock(ip);
    80004804:	802fe0ef          	jal	80002806 <ilock>
  if(ip->nlink < 1)
    80004808:	04a91783          	lh	a5,74(s2)
    8000480c:	06f05763          	blez	a5,8000487a <sys_unlink+0xe8>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004810:	04491703          	lh	a4,68(s2)
    80004814:	4785                	li	a5,1
    80004816:	06f70963          	beq	a4,a5,80004888 <sys_unlink+0xf6>
  memset(&de, 0, sizeof(de));
    8000481a:	4641                	li	a2,16
    8000481c:	4581                	li	a1,0
    8000481e:	fc040513          	addi	a0,s0,-64
    80004822:	92dfb0ef          	jal	8000014e <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80004826:	4741                	li	a4,16
    80004828:	f2c42683          	lw	a3,-212(s0)
    8000482c:	fc040613          	addi	a2,s0,-64
    80004830:	4581                	li	a1,0
    80004832:	8526                	mv	a0,s1
    80004834:	c5efe0ef          	jal	80002c92 <writei>
    80004838:	47c1                	li	a5,16
    8000483a:	08f51b63          	bne	a0,a5,800048d0 <sys_unlink+0x13e>
  if(ip->type == T_DIR){
    8000483e:	04491703          	lh	a4,68(s2)
    80004842:	4785                	li	a5,1
    80004844:	08f70d63          	beq	a4,a5,800048de <sys_unlink+0x14c>
  iunlockput(dp);
    80004848:	8526                	mv	a0,s1
    8000484a:	9c6fe0ef          	jal	80002a10 <iunlockput>
  ip->nlink--;
    8000484e:	04a95783          	lhu	a5,74(s2)
    80004852:	37fd                	addiw	a5,a5,-1
    80004854:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004858:	854a                	mv	a0,s2
    8000485a:	ef9fd0ef          	jal	80002752 <iupdate>
  iunlockput(ip);
    8000485e:	854a                	mv	a0,s2
    80004860:	9b0fe0ef          	jal	80002a10 <iunlockput>
  end_op();
    80004864:	9f7fe0ef          	jal	8000325a <end_op>
  return 0;
    80004868:	4501                	li	a0,0
    8000486a:	64ee                	ld	s1,216(sp)
    8000486c:	694e                	ld	s2,208(sp)
    8000486e:	a849                	j	80004900 <sys_unlink+0x16e>
    end_op();
    80004870:	9ebfe0ef          	jal	8000325a <end_op>
    return -1;
    80004874:	557d                	li	a0,-1
    80004876:	64ee                	ld	s1,216(sp)
    80004878:	a061                	j	80004900 <sys_unlink+0x16e>
    8000487a:	e5ce                	sd	s3,200(sp)
    panic("unlink: nlink < 1");
    8000487c:	00003517          	auipc	a0,0x3
    80004880:	cf450513          	addi	a0,a0,-780 # 80007570 <etext+0x570>
    80004884:	2ca010ef          	jal	80005b4e <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80004888:	04c92703          	lw	a4,76(s2)
    8000488c:	02000793          	li	a5,32
    80004890:	f8e7f5e3          	bgeu	a5,a4,8000481a <sys_unlink+0x88>
    80004894:	e5ce                	sd	s3,200(sp)
    80004896:	02000993          	li	s3,32
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000489a:	4741                	li	a4,16
    8000489c:	86ce                	mv	a3,s3
    8000489e:	f1840613          	addi	a2,s0,-232
    800048a2:	4581                	li	a1,0
    800048a4:	854a                	mv	a0,s2
    800048a6:	af0fe0ef          	jal	80002b96 <readi>
    800048aa:	47c1                	li	a5,16
    800048ac:	00f51c63          	bne	a0,a5,800048c4 <sys_unlink+0x132>
    if(de.inum != 0)
    800048b0:	f1845783          	lhu	a5,-232(s0)
    800048b4:	efa1                	bnez	a5,8000490c <sys_unlink+0x17a>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    800048b6:	29c1                	addiw	s3,s3,16
    800048b8:	04c92783          	lw	a5,76(s2)
    800048bc:	fcf9efe3          	bltu	s3,a5,8000489a <sys_unlink+0x108>
    800048c0:	69ae                	ld	s3,200(sp)
    800048c2:	bfa1                	j	8000481a <sys_unlink+0x88>
      panic("isdirempty: readi");
    800048c4:	00003517          	auipc	a0,0x3
    800048c8:	cc450513          	addi	a0,a0,-828 # 80007588 <etext+0x588>
    800048cc:	282010ef          	jal	80005b4e <panic>
    800048d0:	e5ce                	sd	s3,200(sp)
    panic("unlink: writei");
    800048d2:	00003517          	auipc	a0,0x3
    800048d6:	cce50513          	addi	a0,a0,-818 # 800075a0 <etext+0x5a0>
    800048da:	274010ef          	jal	80005b4e <panic>
    dp->nlink--;
    800048de:	04a4d783          	lhu	a5,74(s1)
    800048e2:	37fd                	addiw	a5,a5,-1
    800048e4:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800048e8:	8526                	mv	a0,s1
    800048ea:	e69fd0ef          	jal	80002752 <iupdate>
    800048ee:	bfa9                	j	80004848 <sys_unlink+0xb6>
    800048f0:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800048f2:	8526                	mv	a0,s1
    800048f4:	91cfe0ef          	jal	80002a10 <iunlockput>
  end_op();
    800048f8:	963fe0ef          	jal	8000325a <end_op>
  return -1;
    800048fc:	557d                	li	a0,-1
    800048fe:	64ee                	ld	s1,216(sp)
}
    80004900:	70ae                	ld	ra,232(sp)
    80004902:	740e                	ld	s0,224(sp)
    80004904:	616d                	addi	sp,sp,240
    80004906:	8082                	ret
    return -1;
    80004908:	557d                	li	a0,-1
    8000490a:	bfdd                	j	80004900 <sys_unlink+0x16e>
    iunlockput(ip);
    8000490c:	854a                	mv	a0,s2
    8000490e:	902fe0ef          	jal	80002a10 <iunlockput>
    goto bad;
    80004912:	694e                	ld	s2,208(sp)
    80004914:	69ae                	ld	s3,200(sp)
    80004916:	bff1                	j	800048f2 <sys_unlink+0x160>

0000000080004918 <sys_open>:

uint64
sys_open(void)
{
    80004918:	7131                	addi	sp,sp,-192
    8000491a:	fd06                	sd	ra,184(sp)
    8000491c:	f922                	sd	s0,176(sp)
    8000491e:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    80004920:	f4c40593          	addi	a1,s0,-180
    80004924:	4505                	li	a0,1
    80004926:	ceafd0ef          	jal	80001e10 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000492a:	08000613          	li	a2,128
    8000492e:	f5040593          	addi	a1,s0,-176
    80004932:	4501                	li	a0,0
    80004934:	d14fd0ef          	jal	80001e48 <argstr>
    80004938:	87aa                	mv	a5,a0
    return -1;
    8000493a:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    8000493c:	0a07c263          	bltz	a5,800049e0 <sys_open+0xc8>
    80004940:	f526                	sd	s1,168(sp)

  begin_op();
    80004942:	8affe0ef          	jal	800031f0 <begin_op>

  if(omode & O_CREATE){
    80004946:	f4c42783          	lw	a5,-180(s0)
    8000494a:	2007f793          	andi	a5,a5,512
    8000494e:	c3d5                	beqz	a5,800049f2 <sys_open+0xda>
    ip = create(path, T_FILE, 0, 0);
    80004950:	4681                	li	a3,0
    80004952:	4601                	li	a2,0
    80004954:	4589                	li	a1,2
    80004956:	f5040513          	addi	a0,s0,-176
    8000495a:	fa4ff0ef          	jal	800040fe <create>
    8000495e:	84aa                	mv	s1,a0
    if(ip == 0){
    80004960:	c541                	beqz	a0,800049e8 <sys_open+0xd0>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80004962:	04449703          	lh	a4,68(s1)
    80004966:	478d                	li	a5,3
    80004968:	00f71763          	bne	a4,a5,80004976 <sys_open+0x5e>
    8000496c:	0464d703          	lhu	a4,70(s1)
    80004970:	47a5                	li	a5,9
    80004972:	0ae7ed63          	bltu	a5,a4,80004a2c <sys_open+0x114>
    80004976:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    80004978:	be1fe0ef          	jal	80003558 <filealloc>
    8000497c:	892a                	mv	s2,a0
    8000497e:	c179                	beqz	a0,80004a44 <sys_open+0x12c>
    80004980:	ed4e                	sd	s3,152(sp)
    80004982:	deaff0ef          	jal	80003f6c <fdalloc>
    80004986:	89aa                	mv	s3,a0
    80004988:	0a054a63          	bltz	a0,80004a3c <sys_open+0x124>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    8000498c:	04449703          	lh	a4,68(s1)
    80004990:	478d                	li	a5,3
    80004992:	0cf70263          	beq	a4,a5,80004a56 <sys_open+0x13e>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    80004996:	4789                	li	a5,2
    80004998:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    8000499c:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    800049a0:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    800049a4:	f4c42783          	lw	a5,-180(s0)
    800049a8:	0017c713          	xori	a4,a5,1
    800049ac:	8b05                	andi	a4,a4,1
    800049ae:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    800049b2:	0037f713          	andi	a4,a5,3
    800049b6:	00e03733          	snez	a4,a4
    800049ba:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    800049be:	4007f793          	andi	a5,a5,1024
    800049c2:	c791                	beqz	a5,800049ce <sys_open+0xb6>
    800049c4:	04449703          	lh	a4,68(s1)
    800049c8:	4789                	li	a5,2
    800049ca:	08f70d63          	beq	a4,a5,80004a64 <sys_open+0x14c>
    itrunc(ip);
  }

  iunlock(ip);
    800049ce:	8526                	mv	a0,s1
    800049d0:	ee5fd0ef          	jal	800028b4 <iunlock>
  end_op();
    800049d4:	887fe0ef          	jal	8000325a <end_op>

  return fd;
    800049d8:	854e                	mv	a0,s3
    800049da:	74aa                	ld	s1,168(sp)
    800049dc:	790a                	ld	s2,160(sp)
    800049de:	69ea                	ld	s3,152(sp)
}
    800049e0:	70ea                	ld	ra,184(sp)
    800049e2:	744a                	ld	s0,176(sp)
    800049e4:	6129                	addi	sp,sp,192
    800049e6:	8082                	ret
      end_op();
    800049e8:	873fe0ef          	jal	8000325a <end_op>
      return -1;
    800049ec:	557d                	li	a0,-1
    800049ee:	74aa                	ld	s1,168(sp)
    800049f0:	bfc5                	j	800049e0 <sys_open+0xc8>
    if((ip = namei(path)) == 0){
    800049f2:	f5040513          	addi	a0,s0,-176
    800049f6:	e26fe0ef          	jal	8000301c <namei>
    800049fa:	84aa                	mv	s1,a0
    800049fc:	c11d                	beqz	a0,80004a22 <sys_open+0x10a>
    ilock(ip);
    800049fe:	e09fd0ef          	jal	80002806 <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    80004a02:	04449703          	lh	a4,68(s1)
    80004a06:	4785                	li	a5,1
    80004a08:	f4f71de3          	bne	a4,a5,80004962 <sys_open+0x4a>
    80004a0c:	f4c42783          	lw	a5,-180(s0)
    80004a10:	d3bd                	beqz	a5,80004976 <sys_open+0x5e>
      iunlockput(ip);
    80004a12:	8526                	mv	a0,s1
    80004a14:	ffdfd0ef          	jal	80002a10 <iunlockput>
      end_op();
    80004a18:	843fe0ef          	jal	8000325a <end_op>
      return -1;
    80004a1c:	557d                	li	a0,-1
    80004a1e:	74aa                	ld	s1,168(sp)
    80004a20:	b7c1                	j	800049e0 <sys_open+0xc8>
      end_op();
    80004a22:	839fe0ef          	jal	8000325a <end_op>
      return -1;
    80004a26:	557d                	li	a0,-1
    80004a28:	74aa                	ld	s1,168(sp)
    80004a2a:	bf5d                	j	800049e0 <sys_open+0xc8>
    iunlockput(ip);
    80004a2c:	8526                	mv	a0,s1
    80004a2e:	fe3fd0ef          	jal	80002a10 <iunlockput>
    end_op();
    80004a32:	829fe0ef          	jal	8000325a <end_op>
    return -1;
    80004a36:	557d                	li	a0,-1
    80004a38:	74aa                	ld	s1,168(sp)
    80004a3a:	b75d                	j	800049e0 <sys_open+0xc8>
      fileclose(f);
    80004a3c:	854a                	mv	a0,s2
    80004a3e:	bbffe0ef          	jal	800035fc <fileclose>
    80004a42:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    80004a44:	8526                	mv	a0,s1
    80004a46:	fcbfd0ef          	jal	80002a10 <iunlockput>
    end_op();
    80004a4a:	811fe0ef          	jal	8000325a <end_op>
    return -1;
    80004a4e:	557d                	li	a0,-1
    80004a50:	74aa                	ld	s1,168(sp)
    80004a52:	790a                	ld	s2,160(sp)
    80004a54:	b771                	j	800049e0 <sys_open+0xc8>
    f->type = FD_DEVICE;
    80004a56:	00f92023          	sw	a5,0(s2)
    f->major = ip->major;
    80004a5a:	04649783          	lh	a5,70(s1)
    80004a5e:	02f91223          	sh	a5,36(s2)
    80004a62:	bf3d                	j	800049a0 <sys_open+0x88>
    itrunc(ip);
    80004a64:	8526                	mv	a0,s1
    80004a66:	e8ffd0ef          	jal	800028f4 <itrunc>
    80004a6a:	b795                	j	800049ce <sys_open+0xb6>

0000000080004a6c <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80004a6c:	7175                	addi	sp,sp,-144
    80004a6e:	e506                	sd	ra,136(sp)
    80004a70:	e122                	sd	s0,128(sp)
    80004a72:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    80004a74:	f7cfe0ef          	jal	800031f0 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    80004a78:	08000613          	li	a2,128
    80004a7c:	f7040593          	addi	a1,s0,-144
    80004a80:	4501                	li	a0,0
    80004a82:	bc6fd0ef          	jal	80001e48 <argstr>
    80004a86:	02054363          	bltz	a0,80004aac <sys_mkdir+0x40>
    80004a8a:	4681                	li	a3,0
    80004a8c:	4601                	li	a2,0
    80004a8e:	4585                	li	a1,1
    80004a90:	f7040513          	addi	a0,s0,-144
    80004a94:	e6aff0ef          	jal	800040fe <create>
    80004a98:	c911                	beqz	a0,80004aac <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004a9a:	f77fd0ef          	jal	80002a10 <iunlockput>
  end_op();
    80004a9e:	fbcfe0ef          	jal	8000325a <end_op>
  return 0;
    80004aa2:	4501                	li	a0,0
}
    80004aa4:	60aa                	ld	ra,136(sp)
    80004aa6:	640a                	ld	s0,128(sp)
    80004aa8:	6149                	addi	sp,sp,144
    80004aaa:	8082                	ret
    end_op();
    80004aac:	faefe0ef          	jal	8000325a <end_op>
    return -1;
    80004ab0:	557d                	li	a0,-1
    80004ab2:	bfcd                	j	80004aa4 <sys_mkdir+0x38>

0000000080004ab4 <sys_mknod>:

uint64
sys_mknod(void)
{
    80004ab4:	7135                	addi	sp,sp,-160
    80004ab6:	ed06                	sd	ra,152(sp)
    80004ab8:	e922                	sd	s0,144(sp)
    80004aba:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80004abc:	f34fe0ef          	jal	800031f0 <begin_op>
  argint(1, &major);
    80004ac0:	f6c40593          	addi	a1,s0,-148
    80004ac4:	4505                	li	a0,1
    80004ac6:	b4afd0ef          	jal	80001e10 <argint>
  argint(2, &minor);
    80004aca:	f6840593          	addi	a1,s0,-152
    80004ace:	4509                	li	a0,2
    80004ad0:	b40fd0ef          	jal	80001e10 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004ad4:	08000613          	li	a2,128
    80004ad8:	f7040593          	addi	a1,s0,-144
    80004adc:	4501                	li	a0,0
    80004ade:	b6afd0ef          	jal	80001e48 <argstr>
    80004ae2:	02054563          	bltz	a0,80004b0c <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    80004ae6:	f6841683          	lh	a3,-152(s0)
    80004aea:	f6c41603          	lh	a2,-148(s0)
    80004aee:	458d                	li	a1,3
    80004af0:	f7040513          	addi	a0,s0,-144
    80004af4:	e0aff0ef          	jal	800040fe <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    80004af8:	c911                	beqz	a0,80004b0c <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80004afa:	f17fd0ef          	jal	80002a10 <iunlockput>
  end_op();
    80004afe:	f5cfe0ef          	jal	8000325a <end_op>
  return 0;
    80004b02:	4501                	li	a0,0
}
    80004b04:	60ea                	ld	ra,152(sp)
    80004b06:	644a                	ld	s0,144(sp)
    80004b08:	610d                	addi	sp,sp,160
    80004b0a:	8082                	ret
    end_op();
    80004b0c:	f4efe0ef          	jal	8000325a <end_op>
    return -1;
    80004b10:	557d                	li	a0,-1
    80004b12:	bfcd                	j	80004b04 <sys_mknod+0x50>

0000000080004b14 <sys_chdir>:

uint64
sys_chdir(void)
{
    80004b14:	7135                	addi	sp,sp,-160
    80004b16:	ed06                	sd	ra,152(sp)
    80004b18:	e922                	sd	s0,144(sp)
    80004b1a:	e14a                	sd	s2,128(sp)
    80004b1c:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    80004b1e:	b6efc0ef          	jal	80000e8c <myproc>
    80004b22:	892a                	mv	s2,a0
  
  begin_op();
    80004b24:	eccfe0ef          	jal	800031f0 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    80004b28:	08000613          	li	a2,128
    80004b2c:	f6040593          	addi	a1,s0,-160
    80004b30:	4501                	li	a0,0
    80004b32:	b16fd0ef          	jal	80001e48 <argstr>
    80004b36:	04054363          	bltz	a0,80004b7c <sys_chdir+0x68>
    80004b3a:	e526                	sd	s1,136(sp)
    80004b3c:	f6040513          	addi	a0,s0,-160
    80004b40:	cdcfe0ef          	jal	8000301c <namei>
    80004b44:	84aa                	mv	s1,a0
    80004b46:	c915                	beqz	a0,80004b7a <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    80004b48:	cbffd0ef          	jal	80002806 <ilock>
  if(ip->type != T_DIR){
    80004b4c:	04449703          	lh	a4,68(s1)
    80004b50:	4785                	li	a5,1
    80004b52:	02f71963          	bne	a4,a5,80004b84 <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    80004b56:	8526                	mv	a0,s1
    80004b58:	d5dfd0ef          	jal	800028b4 <iunlock>
  iput(p->cwd);
    80004b5c:	15093503          	ld	a0,336(s2)
    80004b60:	e29fd0ef          	jal	80002988 <iput>
  end_op();
    80004b64:	ef6fe0ef          	jal	8000325a <end_op>
  p->cwd = ip;
    80004b68:	14993823          	sd	s1,336(s2)
  return 0;
    80004b6c:	4501                	li	a0,0
    80004b6e:	64aa                	ld	s1,136(sp)
}
    80004b70:	60ea                	ld	ra,152(sp)
    80004b72:	644a                	ld	s0,144(sp)
    80004b74:	690a                	ld	s2,128(sp)
    80004b76:	610d                	addi	sp,sp,160
    80004b78:	8082                	ret
    80004b7a:	64aa                	ld	s1,136(sp)
    end_op();
    80004b7c:	edefe0ef          	jal	8000325a <end_op>
    return -1;
    80004b80:	557d                	li	a0,-1
    80004b82:	b7fd                	j	80004b70 <sys_chdir+0x5c>
    iunlockput(ip);
    80004b84:	8526                	mv	a0,s1
    80004b86:	e8bfd0ef          	jal	80002a10 <iunlockput>
    end_op();
    80004b8a:	ed0fe0ef          	jal	8000325a <end_op>
    return -1;
    80004b8e:	557d                	li	a0,-1
    80004b90:	64aa                	ld	s1,136(sp)
    80004b92:	bff9                	j	80004b70 <sys_chdir+0x5c>

0000000080004b94 <sys_exec>:

uint64
sys_exec(void)
{
    80004b94:	7121                	addi	sp,sp,-448
    80004b96:	ff06                	sd	ra,440(sp)
    80004b98:	fb22                	sd	s0,432(sp)
    80004b9a:	0380                	addi	s0,sp,448
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80004b9c:	e4840593          	addi	a1,s0,-440
    80004ba0:	4505                	li	a0,1
    80004ba2:	a8afd0ef          	jal	80001e2c <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    80004ba6:	08000613          	li	a2,128
    80004baa:	f5040593          	addi	a1,s0,-176
    80004bae:	4501                	li	a0,0
    80004bb0:	a98fd0ef          	jal	80001e48 <argstr>
    80004bb4:	87aa                	mv	a5,a0
    return -1;
    80004bb6:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    80004bb8:	0c07c463          	bltz	a5,80004c80 <sys_exec+0xec>
    80004bbc:	f726                	sd	s1,424(sp)
    80004bbe:	f34a                	sd	s2,416(sp)
    80004bc0:	ef4e                	sd	s3,408(sp)
    80004bc2:	eb52                	sd	s4,400(sp)
  }
  memset(argv, 0, sizeof(argv));
    80004bc4:	10000613          	li	a2,256
    80004bc8:	4581                	li	a1,0
    80004bca:	e5040513          	addi	a0,s0,-432
    80004bce:	d80fb0ef          	jal	8000014e <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    80004bd2:	e5040493          	addi	s1,s0,-432
  memset(argv, 0, sizeof(argv));
    80004bd6:	89a6                	mv	s3,s1
    80004bd8:	4901                	li	s2,0
    if(i >= NELEM(argv)){
    80004bda:	02000a13          	li	s4,32
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    80004bde:	00391513          	slli	a0,s2,0x3
    80004be2:	e4040593          	addi	a1,s0,-448
    80004be6:	e4843783          	ld	a5,-440(s0)
    80004bea:	953e                	add	a0,a0,a5
    80004bec:	99afd0ef          	jal	80001d86 <fetchaddr>
    80004bf0:	02054663          	bltz	a0,80004c1c <sys_exec+0x88>
      goto bad;
    }
    if(uarg == 0){
    80004bf4:	e4043783          	ld	a5,-448(s0)
    80004bf8:	c3a9                	beqz	a5,80004c3a <sys_exec+0xa6>
      argv[i] = 0;
      break;
    }
    argv[i] = kalloc();
    80004bfa:	d04fb0ef          	jal	800000fe <kalloc>
    80004bfe:	85aa                	mv	a1,a0
    80004c00:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    80004c04:	cd01                	beqz	a0,80004c1c <sys_exec+0x88>
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    80004c06:	6605                	lui	a2,0x1
    80004c08:	e4043503          	ld	a0,-448(s0)
    80004c0c:	9c4fd0ef          	jal	80001dd0 <fetchstr>
    80004c10:	00054663          	bltz	a0,80004c1c <sys_exec+0x88>
    if(i >= NELEM(argv)){
    80004c14:	0905                	addi	s2,s2,1
    80004c16:	09a1                	addi	s3,s3,8
    80004c18:	fd4913e3          	bne	s2,s4,80004bde <sys_exec+0x4a>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004c1c:	f5040913          	addi	s2,s0,-176
    80004c20:	6088                	ld	a0,0(s1)
    80004c22:	c931                	beqz	a0,80004c76 <sys_exec+0xe2>
    kfree(argv[i]);
    80004c24:	bf8fb0ef          	jal	8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004c28:	04a1                	addi	s1,s1,8
    80004c2a:	ff249be3          	bne	s1,s2,80004c20 <sys_exec+0x8c>
  return -1;
    80004c2e:	557d                	li	a0,-1
    80004c30:	74ba                	ld	s1,424(sp)
    80004c32:	791a                	ld	s2,416(sp)
    80004c34:	69fa                	ld	s3,408(sp)
    80004c36:	6a5a                	ld	s4,400(sp)
    80004c38:	a0a1                	j	80004c80 <sys_exec+0xec>
      argv[i] = 0;
    80004c3a:	0009079b          	sext.w	a5,s2
    80004c3e:	078e                	slli	a5,a5,0x3
    80004c40:	fd078793          	addi	a5,a5,-48
    80004c44:	97a2                	add	a5,a5,s0
    80004c46:	e807b023          	sd	zero,-384(a5)
  int ret = kexec(path, argv);
    80004c4a:	e5040593          	addi	a1,s0,-432
    80004c4e:	f5040513          	addi	a0,s0,-176
    80004c52:	fa9fe0ef          	jal	80003bfa <kexec>
    80004c56:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004c58:	f5040993          	addi	s3,s0,-176
    80004c5c:	6088                	ld	a0,0(s1)
    80004c5e:	c511                	beqz	a0,80004c6a <sys_exec+0xd6>
    kfree(argv[i]);
    80004c60:	bbcfb0ef          	jal	8000001c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80004c64:	04a1                	addi	s1,s1,8
    80004c66:	ff349be3          	bne	s1,s3,80004c5c <sys_exec+0xc8>
  return ret;
    80004c6a:	854a                	mv	a0,s2
    80004c6c:	74ba                	ld	s1,424(sp)
    80004c6e:	791a                	ld	s2,416(sp)
    80004c70:	69fa                	ld	s3,408(sp)
    80004c72:	6a5a                	ld	s4,400(sp)
    80004c74:	a031                	j	80004c80 <sys_exec+0xec>
  return -1;
    80004c76:	557d                	li	a0,-1
    80004c78:	74ba                	ld	s1,424(sp)
    80004c7a:	791a                	ld	s2,416(sp)
    80004c7c:	69fa                	ld	s3,408(sp)
    80004c7e:	6a5a                	ld	s4,400(sp)
}
    80004c80:	70fa                	ld	ra,440(sp)
    80004c82:	745a                	ld	s0,432(sp)
    80004c84:	6139                	addi	sp,sp,448
    80004c86:	8082                	ret

0000000080004c88 <sys_pipe>:

uint64
sys_pipe(void)
{
    80004c88:	7139                	addi	sp,sp,-64
    80004c8a:	fc06                	sd	ra,56(sp)
    80004c8c:	f822                	sd	s0,48(sp)
    80004c8e:	f426                	sd	s1,40(sp)
    80004c90:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80004c92:	9fafc0ef          	jal	80000e8c <myproc>
    80004c96:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80004c98:	fd840593          	addi	a1,s0,-40
    80004c9c:	4501                	li	a0,0
    80004c9e:	98efd0ef          	jal	80001e2c <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80004ca2:	fc840593          	addi	a1,s0,-56
    80004ca6:	fd040513          	addi	a0,s0,-48
    80004caa:	c5dfe0ef          	jal	80003906 <pipealloc>
    return -1;
    80004cae:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    80004cb0:	0a054463          	bltz	a0,80004d58 <sys_pipe+0xd0>
  fd0 = -1;
    80004cb4:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    80004cb8:	fd043503          	ld	a0,-48(s0)
    80004cbc:	ab0ff0ef          	jal	80003f6c <fdalloc>
    80004cc0:	fca42223          	sw	a0,-60(s0)
    80004cc4:	08054163          	bltz	a0,80004d46 <sys_pipe+0xbe>
    80004cc8:	fc843503          	ld	a0,-56(s0)
    80004ccc:	aa0ff0ef          	jal	80003f6c <fdalloc>
    80004cd0:	fca42023          	sw	a0,-64(s0)
    80004cd4:	06054063          	bltz	a0,80004d34 <sys_pipe+0xac>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80004cd8:	4691                	li	a3,4
    80004cda:	fc440613          	addi	a2,s0,-60
    80004cde:	fd843583          	ld	a1,-40(s0)
    80004ce2:	68a8                	ld	a0,80(s1)
    80004ce4:	ec5fb0ef          	jal	80000ba8 <copyout>
    80004ce8:	00054e63          	bltz	a0,80004d04 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    80004cec:	4691                	li	a3,4
    80004cee:	fc040613          	addi	a2,s0,-64
    80004cf2:	fd843583          	ld	a1,-40(s0)
    80004cf6:	0591                	addi	a1,a1,4
    80004cf8:	68a8                	ld	a0,80(s1)
    80004cfa:	eaffb0ef          	jal	80000ba8 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    80004cfe:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    80004d00:	04055c63          	bgez	a0,80004d58 <sys_pipe+0xd0>
    p->ofile[fd0] = 0;
    80004d04:	fc442783          	lw	a5,-60(s0)
    80004d08:	07e9                	addi	a5,a5,26
    80004d0a:	078e                	slli	a5,a5,0x3
    80004d0c:	97a6                	add	a5,a5,s1
    80004d0e:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80004d12:	fc042783          	lw	a5,-64(s0)
    80004d16:	07e9                	addi	a5,a5,26
    80004d18:	078e                	slli	a5,a5,0x3
    80004d1a:	94be                	add	s1,s1,a5
    80004d1c:	0004b023          	sd	zero,0(s1)
    fileclose(rf);
    80004d20:	fd043503          	ld	a0,-48(s0)
    80004d24:	8d9fe0ef          	jal	800035fc <fileclose>
    fileclose(wf);
    80004d28:	fc843503          	ld	a0,-56(s0)
    80004d2c:	8d1fe0ef          	jal	800035fc <fileclose>
    return -1;
    80004d30:	57fd                	li	a5,-1
    80004d32:	a01d                	j	80004d58 <sys_pipe+0xd0>
    if(fd0 >= 0)
    80004d34:	fc442783          	lw	a5,-60(s0)
    80004d38:	0007c763          	bltz	a5,80004d46 <sys_pipe+0xbe>
      p->ofile[fd0] = 0;
    80004d3c:	07e9                	addi	a5,a5,26
    80004d3e:	078e                	slli	a5,a5,0x3
    80004d40:	97a6                	add	a5,a5,s1
    80004d42:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80004d46:	fd043503          	ld	a0,-48(s0)
    80004d4a:	8b3fe0ef          	jal	800035fc <fileclose>
    fileclose(wf);
    80004d4e:	fc843503          	ld	a0,-56(s0)
    80004d52:	8abfe0ef          	jal	800035fc <fileclose>
    return -1;
    80004d56:	57fd                	li	a5,-1
}
    80004d58:	853e                	mv	a0,a5
    80004d5a:	70e2                	ld	ra,56(sp)
    80004d5c:	7442                	ld	s0,48(sp)
    80004d5e:	74a2                	ld	s1,40(sp)
    80004d60:	6121                	addi	sp,sp,64
    80004d62:	8082                	ret
	...

0000000080004d70 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80004d70:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80004d72:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80004d74:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80004d76:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80004d78:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    80004d7a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    80004d7c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    80004d7e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80004d80:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80004d82:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80004d84:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80004d86:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80004d88:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    80004d8a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    80004d8c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    80004d8e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80004d90:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80004d92:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80004d94:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80004d96:	f01fc0ef          	jal	80001c96 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    80004d9a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    80004d9c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    80004d9e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80004da0:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80004da2:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80004da4:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80004da6:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80004da8:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    80004daa:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    80004dac:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    80004dae:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    80004db0:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    80004db2:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    80004db4:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    80004db6:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    80004db8:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    80004dba:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    80004dbc:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    80004dbe:	10200073          	sret
	...

0000000080004dce <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    80004dce:	1141                	addi	sp,sp,-16
    80004dd0:	e422                	sd	s0,8(sp)
    80004dd2:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    80004dd4:	0c0007b7          	lui	a5,0xc000
    80004dd8:	4705                	li	a4,1
    80004dda:	d798                	sw	a4,40(a5)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    80004ddc:	0c0007b7          	lui	a5,0xc000
    80004de0:	c3d8                	sw	a4,4(a5)
}
    80004de2:	6422                	ld	s0,8(sp)
    80004de4:	0141                	addi	sp,sp,16
    80004de6:	8082                	ret

0000000080004de8 <plicinithart>:

void
plicinithart(void)
{
    80004de8:	1141                	addi	sp,sp,-16
    80004dea:	e406                	sd	ra,8(sp)
    80004dec:	e022                	sd	s0,0(sp)
    80004dee:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004df0:	870fc0ef          	jal	80000e60 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    80004df4:	0085171b          	slliw	a4,a0,0x8
    80004df8:	0c0027b7          	lui	a5,0xc002
    80004dfc:	97ba                	add	a5,a5,a4
    80004dfe:	40200713          	li	a4,1026
    80004e02:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    80004e06:	00d5151b          	slliw	a0,a0,0xd
    80004e0a:	0c2017b7          	lui	a5,0xc201
    80004e0e:	97aa                	add	a5,a5,a0
    80004e10:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80004e14:	60a2                	ld	ra,8(sp)
    80004e16:	6402                	ld	s0,0(sp)
    80004e18:	0141                	addi	sp,sp,16
    80004e1a:	8082                	ret

0000000080004e1c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    80004e1c:	1141                	addi	sp,sp,-16
    80004e1e:	e406                	sd	ra,8(sp)
    80004e20:	e022                	sd	s0,0(sp)
    80004e22:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80004e24:	83cfc0ef          	jal	80000e60 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80004e28:	00d5151b          	slliw	a0,a0,0xd
    80004e2c:	0c2017b7          	lui	a5,0xc201
    80004e30:	97aa                	add	a5,a5,a0
  return irq;
}
    80004e32:	43c8                	lw	a0,4(a5)
    80004e34:	60a2                	ld	ra,8(sp)
    80004e36:	6402                	ld	s0,0(sp)
    80004e38:	0141                	addi	sp,sp,16
    80004e3a:	8082                	ret

0000000080004e3c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    80004e3c:	1101                	addi	sp,sp,-32
    80004e3e:	ec06                	sd	ra,24(sp)
    80004e40:	e822                	sd	s0,16(sp)
    80004e42:	e426                	sd	s1,8(sp)
    80004e44:	1000                	addi	s0,sp,32
    80004e46:	84aa                	mv	s1,a0
  int hart = cpuid();
    80004e48:	818fc0ef          	jal	80000e60 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    80004e4c:	00d5151b          	slliw	a0,a0,0xd
    80004e50:	0c2017b7          	lui	a5,0xc201
    80004e54:	97aa                	add	a5,a5,a0
    80004e56:	c3c4                	sw	s1,4(a5)
}
    80004e58:	60e2                	ld	ra,24(sp)
    80004e5a:	6442                	ld	s0,16(sp)
    80004e5c:	64a2                	ld	s1,8(sp)
    80004e5e:	6105                	addi	sp,sp,32
    80004e60:	8082                	ret

0000000080004e62 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80004e62:	1141                	addi	sp,sp,-16
    80004e64:	e406                	sd	ra,8(sp)
    80004e66:	e022                	sd	s0,0(sp)
    80004e68:	0800                	addi	s0,sp,16
  if(i >= NUM)
    80004e6a:	479d                	li	a5,7
    80004e6c:	04a7ca63          	blt	a5,a0,80004ec0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80004e70:	00020797          	auipc	a5,0x20
    80004e74:	59078793          	addi	a5,a5,1424 # 80025400 <disk>
    80004e78:	97aa                	add	a5,a5,a0
    80004e7a:	0187c783          	lbu	a5,24(a5)
    80004e7e:	e7b9                	bnez	a5,80004ecc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80004e80:	00451693          	slli	a3,a0,0x4
    80004e84:	00020797          	auipc	a5,0x20
    80004e88:	57c78793          	addi	a5,a5,1404 # 80025400 <disk>
    80004e8c:	6398                	ld	a4,0(a5)
    80004e8e:	9736                	add	a4,a4,a3
    80004e90:	00073023          	sd	zero,0(a4)
  disk.desc[i].len = 0;
    80004e94:	6398                	ld	a4,0(a5)
    80004e96:	9736                	add	a4,a4,a3
    80004e98:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    80004e9c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80004ea0:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80004ea4:	97aa                	add	a5,a5,a0
    80004ea6:	4705                	li	a4,1
    80004ea8:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    80004eac:	00020517          	auipc	a0,0x20
    80004eb0:	56c50513          	addi	a0,a0,1388 # 80025418 <disk+0x18>
    80004eb4:	e98fc0ef          	jal	8000154c <wakeup>
}
    80004eb8:	60a2                	ld	ra,8(sp)
    80004eba:	6402                	ld	s0,0(sp)
    80004ebc:	0141                	addi	sp,sp,16
    80004ebe:	8082                	ret
    panic("free_desc 1");
    80004ec0:	00002517          	auipc	a0,0x2
    80004ec4:	6f050513          	addi	a0,a0,1776 # 800075b0 <etext+0x5b0>
    80004ec8:	487000ef          	jal	80005b4e <panic>
    panic("free_desc 2");
    80004ecc:	00002517          	auipc	a0,0x2
    80004ed0:	6f450513          	addi	a0,a0,1780 # 800075c0 <etext+0x5c0>
    80004ed4:	47b000ef          	jal	80005b4e <panic>

0000000080004ed8 <virtio_disk_init>:
{
    80004ed8:	1101                	addi	sp,sp,-32
    80004eda:	ec06                	sd	ra,24(sp)
    80004edc:	e822                	sd	s0,16(sp)
    80004ede:	e426                	sd	s1,8(sp)
    80004ee0:	e04a                	sd	s2,0(sp)
    80004ee2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    80004ee4:	00002597          	auipc	a1,0x2
    80004ee8:	6ec58593          	addi	a1,a1,1772 # 800075d0 <etext+0x5d0>
    80004eec:	00020517          	auipc	a0,0x20
    80004ef0:	63c50513          	addi	a0,a0,1596 # 80025528 <disk+0x128>
    80004ef4:	697000ef          	jal	80005d8a <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004ef8:	100017b7          	lui	a5,0x10001
    80004efc:	4398                	lw	a4,0(a5)
    80004efe:	2701                	sext.w	a4,a4
    80004f00:	747277b7          	lui	a5,0x74727
    80004f04:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    80004f08:	18f71063          	bne	a4,a5,80005088 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80004f0c:	100017b7          	lui	a5,0x10001
    80004f10:	0791                	addi	a5,a5,4 # 10001004 <_entry-0x6fffeffc>
    80004f12:	439c                	lw	a5,0(a5)
    80004f14:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80004f16:	4709                	li	a4,2
    80004f18:	16e79863          	bne	a5,a4,80005088 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004f1c:	100017b7          	lui	a5,0x10001
    80004f20:	07a1                	addi	a5,a5,8 # 10001008 <_entry-0x6fffeff8>
    80004f22:	439c                	lw	a5,0(a5)
    80004f24:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80004f26:	16e79163          	bne	a5,a4,80005088 <virtio_disk_init+0x1b0>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80004f2a:	100017b7          	lui	a5,0x10001
    80004f2e:	47d8                	lw	a4,12(a5)
    80004f30:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    80004f32:	554d47b7          	lui	a5,0x554d4
    80004f36:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80004f3a:	14f71763          	bne	a4,a5,80005088 <virtio_disk_init+0x1b0>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004f3e:	100017b7          	lui	a5,0x10001
    80004f42:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80004f46:	4705                	li	a4,1
    80004f48:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004f4a:	470d                	li	a4,3
    80004f4c:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    80004f4e:	10001737          	lui	a4,0x10001
    80004f52:	4b14                	lw	a3,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80004f54:	c7ffe737          	lui	a4,0xc7ffe
    80004f58:	75f70713          	addi	a4,a4,1887 # ffffffffc7ffe75f <end+0xffffffff47fd1147>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80004f5c:	8ef9                	and	a3,a3,a4
    80004f5e:	10001737          	lui	a4,0x10001
    80004f62:	d314                	sw	a3,32(a4)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004f64:	472d                	li	a4,11
    80004f66:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80004f68:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80004f6c:	439c                	lw	a5,0(a5)
    80004f6e:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    80004f72:	8ba1                	andi	a5,a5,8
    80004f74:	12078063          	beqz	a5,80005094 <virtio_disk_init+0x1bc>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80004f78:	100017b7          	lui	a5,0x10001
    80004f7c:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    80004f80:	100017b7          	lui	a5,0x10001
    80004f84:	04478793          	addi	a5,a5,68 # 10001044 <_entry-0x6fffefbc>
    80004f88:	439c                	lw	a5,0(a5)
    80004f8a:	2781                	sext.w	a5,a5
    80004f8c:	10079a63          	bnez	a5,800050a0 <virtio_disk_init+0x1c8>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80004f90:	100017b7          	lui	a5,0x10001
    80004f94:	03478793          	addi	a5,a5,52 # 10001034 <_entry-0x6fffefcc>
    80004f98:	439c                	lw	a5,0(a5)
    80004f9a:	2781                	sext.w	a5,a5
  if(max == 0)
    80004f9c:	10078863          	beqz	a5,800050ac <virtio_disk_init+0x1d4>
  if(max < NUM)
    80004fa0:	471d                	li	a4,7
    80004fa2:	10f77b63          	bgeu	a4,a5,800050b8 <virtio_disk_init+0x1e0>
  disk.desc = kalloc();
    80004fa6:	958fb0ef          	jal	800000fe <kalloc>
    80004faa:	00020497          	auipc	s1,0x20
    80004fae:	45648493          	addi	s1,s1,1110 # 80025400 <disk>
    80004fb2:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80004fb4:	94afb0ef          	jal	800000fe <kalloc>
    80004fb8:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    80004fba:	944fb0ef          	jal	800000fe <kalloc>
    80004fbe:	87aa                	mv	a5,a0
    80004fc0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    80004fc2:	6088                	ld	a0,0(s1)
    80004fc4:	10050063          	beqz	a0,800050c4 <virtio_disk_init+0x1ec>
    80004fc8:	00020717          	auipc	a4,0x20
    80004fcc:	44073703          	ld	a4,1088(a4) # 80025408 <disk+0x8>
    80004fd0:	0e070a63          	beqz	a4,800050c4 <virtio_disk_init+0x1ec>
    80004fd4:	0e078863          	beqz	a5,800050c4 <virtio_disk_init+0x1ec>
  memset(disk.desc, 0, PGSIZE);
    80004fd8:	6605                	lui	a2,0x1
    80004fda:	4581                	li	a1,0
    80004fdc:	972fb0ef          	jal	8000014e <memset>
  memset(disk.avail, 0, PGSIZE);
    80004fe0:	00020497          	auipc	s1,0x20
    80004fe4:	42048493          	addi	s1,s1,1056 # 80025400 <disk>
    80004fe8:	6605                	lui	a2,0x1
    80004fea:	4581                	li	a1,0
    80004fec:	6488                	ld	a0,8(s1)
    80004fee:	960fb0ef          	jal	8000014e <memset>
  memset(disk.used, 0, PGSIZE);
    80004ff2:	6605                	lui	a2,0x1
    80004ff4:	4581                	li	a1,0
    80004ff6:	6888                	ld	a0,16(s1)
    80004ff8:	956fb0ef          	jal	8000014e <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    80004ffc:	100017b7          	lui	a5,0x10001
    80005000:	4721                	li	a4,8
    80005002:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    80005004:	4098                	lw	a4,0(s1)
    80005006:	100017b7          	lui	a5,0x10001
    8000500a:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    8000500e:	40d8                	lw	a4,4(s1)
    80005010:	100017b7          	lui	a5,0x10001
    80005014:	08e7a223          	sw	a4,132(a5) # 10001084 <_entry-0x6fffef7c>
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    80005018:	649c                	ld	a5,8(s1)
    8000501a:	0007869b          	sext.w	a3,a5
    8000501e:	10001737          	lui	a4,0x10001
    80005022:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    80005026:	9781                	srai	a5,a5,0x20
    80005028:	10001737          	lui	a4,0x10001
    8000502c:	08f72a23          	sw	a5,148(a4) # 10001094 <_entry-0x6fffef6c>
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005030:	689c                	ld	a5,16(s1)
    80005032:	0007869b          	sext.w	a3,a5
    80005036:	10001737          	lui	a4,0x10001
    8000503a:	0ad72023          	sw	a3,160(a4) # 100010a0 <_entry-0x6fffef60>
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000503e:	9781                	srai	a5,a5,0x20
    80005040:	10001737          	lui	a4,0x10001
    80005044:	0af72223          	sw	a5,164(a4) # 100010a4 <_entry-0x6fffef5c>
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005048:	10001737          	lui	a4,0x10001
    8000504c:	4785                	li	a5,1
    8000504e:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005050:	00f48c23          	sb	a5,24(s1)
    80005054:	00f48ca3          	sb	a5,25(s1)
    80005058:	00f48d23          	sb	a5,26(s1)
    8000505c:	00f48da3          	sb	a5,27(s1)
    80005060:	00f48e23          	sb	a5,28(s1)
    80005064:	00f48ea3          	sb	a5,29(s1)
    80005068:	00f48f23          	sb	a5,30(s1)
    8000506c:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005070:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005074:	100017b7          	lui	a5,0x10001
    80005078:	0727a823          	sw	s2,112(a5) # 10001070 <_entry-0x6fffef90>
}
    8000507c:	60e2                	ld	ra,24(sp)
    8000507e:	6442                	ld	s0,16(sp)
    80005080:	64a2                	ld	s1,8(sp)
    80005082:	6902                	ld	s2,0(sp)
    80005084:	6105                	addi	sp,sp,32
    80005086:	8082                	ret
    panic("could not find virtio disk");
    80005088:	00002517          	auipc	a0,0x2
    8000508c:	55850513          	addi	a0,a0,1368 # 800075e0 <etext+0x5e0>
    80005090:	2bf000ef          	jal	80005b4e <panic>
    panic("virtio disk FEATURES_OK unset");
    80005094:	00002517          	auipc	a0,0x2
    80005098:	56c50513          	addi	a0,a0,1388 # 80007600 <etext+0x600>
    8000509c:	2b3000ef          	jal	80005b4e <panic>
    panic("virtio disk should not be ready");
    800050a0:	00002517          	auipc	a0,0x2
    800050a4:	58050513          	addi	a0,a0,1408 # 80007620 <etext+0x620>
    800050a8:	2a7000ef          	jal	80005b4e <panic>
    panic("virtio disk has no queue 0");
    800050ac:	00002517          	auipc	a0,0x2
    800050b0:	59450513          	addi	a0,a0,1428 # 80007640 <etext+0x640>
    800050b4:	29b000ef          	jal	80005b4e <panic>
    panic("virtio disk max queue too short");
    800050b8:	00002517          	auipc	a0,0x2
    800050bc:	5a850513          	addi	a0,a0,1448 # 80007660 <etext+0x660>
    800050c0:	28f000ef          	jal	80005b4e <panic>
    panic("virtio disk kalloc");
    800050c4:	00002517          	auipc	a0,0x2
    800050c8:	5bc50513          	addi	a0,a0,1468 # 80007680 <etext+0x680>
    800050cc:	283000ef          	jal	80005b4e <panic>

00000000800050d0 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    800050d0:	7159                	addi	sp,sp,-112
    800050d2:	f486                	sd	ra,104(sp)
    800050d4:	f0a2                	sd	s0,96(sp)
    800050d6:	eca6                	sd	s1,88(sp)
    800050d8:	e8ca                	sd	s2,80(sp)
    800050da:	e4ce                	sd	s3,72(sp)
    800050dc:	e0d2                	sd	s4,64(sp)
    800050de:	fc56                	sd	s5,56(sp)
    800050e0:	f85a                	sd	s6,48(sp)
    800050e2:	f45e                	sd	s7,40(sp)
    800050e4:	f062                	sd	s8,32(sp)
    800050e6:	ec66                	sd	s9,24(sp)
    800050e8:	1880                	addi	s0,sp,112
    800050ea:	8a2a                	mv	s4,a0
    800050ec:	8bae                	mv	s7,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800050ee:	00c52c83          	lw	s9,12(a0)
    800050f2:	001c9c9b          	slliw	s9,s9,0x1
    800050f6:	1c82                	slli	s9,s9,0x20
    800050f8:	020cdc93          	srli	s9,s9,0x20

  acquire(&disk.vdisk_lock);
    800050fc:	00020517          	auipc	a0,0x20
    80005100:	42c50513          	addi	a0,a0,1068 # 80025528 <disk+0x128>
    80005104:	507000ef          	jal	80005e0a <acquire>
  for(int i = 0; i < 3; i++){
    80005108:	4981                	li	s3,0
  for(int i = 0; i < NUM; i++){
    8000510a:	44a1                	li	s1,8
      disk.free[i] = 0;
    8000510c:	00020b17          	auipc	s6,0x20
    80005110:	2f4b0b13          	addi	s6,s6,756 # 80025400 <disk>
  for(int i = 0; i < 3; i++){
    80005114:	4a8d                	li	s5,3
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005116:	00020c17          	auipc	s8,0x20
    8000511a:	412c0c13          	addi	s8,s8,1042 # 80025528 <disk+0x128>
    8000511e:	a8b9                	j	8000517c <virtio_disk_rw+0xac>
      disk.free[i] = 0;
    80005120:	00fb0733          	add	a4,s6,a5
    80005124:	00070c23          	sb	zero,24(a4) # 10001018 <_entry-0x6fffefe8>
    idx[i] = alloc_desc();
    80005128:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    8000512a:	0207c563          	bltz	a5,80005154 <virtio_disk_rw+0x84>
  for(int i = 0; i < 3; i++){
    8000512e:	2905                	addiw	s2,s2,1
    80005130:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    80005132:	05590963          	beq	s2,s5,80005184 <virtio_disk_rw+0xb4>
    idx[i] = alloc_desc();
    80005136:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    80005138:	00020717          	auipc	a4,0x20
    8000513c:	2c870713          	addi	a4,a4,712 # 80025400 <disk>
    80005140:	87ce                	mv	a5,s3
    if(disk.free[i]){
    80005142:	01874683          	lbu	a3,24(a4)
    80005146:	fee9                	bnez	a3,80005120 <virtio_disk_rw+0x50>
  for(int i = 0; i < NUM; i++){
    80005148:	2785                	addiw	a5,a5,1
    8000514a:	0705                	addi	a4,a4,1
    8000514c:	fe979be3          	bne	a5,s1,80005142 <virtio_disk_rw+0x72>
    idx[i] = alloc_desc();
    80005150:	57fd                	li	a5,-1
    80005152:	c19c                	sw	a5,0(a1)
      for(int j = 0; j < i; j++)
    80005154:	01205d63          	blez	s2,8000516e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005158:	f9042503          	lw	a0,-112(s0)
    8000515c:	d07ff0ef          	jal	80004e62 <free_desc>
      for(int j = 0; j < i; j++)
    80005160:	4785                	li	a5,1
    80005162:	0127d663          	bge	a5,s2,8000516e <virtio_disk_rw+0x9e>
        free_desc(idx[j]);
    80005166:	f9442503          	lw	a0,-108(s0)
    8000516a:	cf9ff0ef          	jal	80004e62 <free_desc>
    sleep(&disk.free[0], &disk.vdisk_lock);
    8000516e:	85e2                	mv	a1,s8
    80005170:	00020517          	auipc	a0,0x20
    80005174:	2a850513          	addi	a0,a0,680 # 80025418 <disk+0x18>
    80005178:	b88fc0ef          	jal	80001500 <sleep>
  for(int i = 0; i < 3; i++){
    8000517c:	f9040613          	addi	a2,s0,-112
    80005180:	894e                	mv	s2,s3
    80005182:	bf55                	j	80005136 <virtio_disk_rw+0x66>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005184:	f9042503          	lw	a0,-112(s0)
    80005188:	00451693          	slli	a3,a0,0x4

  if(write)
    8000518c:	00020797          	auipc	a5,0x20
    80005190:	27478793          	addi	a5,a5,628 # 80025400 <disk>
    80005194:	00a50713          	addi	a4,a0,10
    80005198:	0712                	slli	a4,a4,0x4
    8000519a:	973e                	add	a4,a4,a5
    8000519c:	01703633          	snez	a2,s7
    800051a0:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    800051a2:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    800051a6:	01973823          	sd	s9,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    800051aa:	6398                	ld	a4,0(a5)
    800051ac:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    800051ae:	0a868613          	addi	a2,a3,168
    800051b2:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    800051b4:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    800051b6:	6390                	ld	a2,0(a5)
    800051b8:	00d605b3          	add	a1,a2,a3
    800051bc:	4741                	li	a4,16
    800051be:	c598                	sw	a4,8(a1)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    800051c0:	4805                	li	a6,1
    800051c2:	01059623          	sh	a6,12(a1)
  disk.desc[idx[0]].next = idx[1];
    800051c6:	f9442703          	lw	a4,-108(s0)
    800051ca:	00e59723          	sh	a4,14(a1)

  disk.desc[idx[1]].addr = (uint64) b->data;
    800051ce:	0712                	slli	a4,a4,0x4
    800051d0:	963a                	add	a2,a2,a4
    800051d2:	058a0593          	addi	a1,s4,88
    800051d6:	e20c                	sd	a1,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    800051d8:	0007b883          	ld	a7,0(a5)
    800051dc:	9746                	add	a4,a4,a7
    800051de:	40000613          	li	a2,1024
    800051e2:	c710                	sw	a2,8(a4)
  if(write)
    800051e4:	001bb613          	seqz	a2,s7
    800051e8:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800051ec:	00166613          	ori	a2,a2,1
    800051f0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800051f4:	f9842583          	lw	a1,-104(s0)
    800051f8:	00b71723          	sh	a1,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800051fc:	00250613          	addi	a2,a0,2
    80005200:	0612                	slli	a2,a2,0x4
    80005202:	963e                	add	a2,a2,a5
    80005204:	577d                	li	a4,-1
    80005206:	00e60823          	sb	a4,16(a2)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    8000520a:	0592                	slli	a1,a1,0x4
    8000520c:	98ae                	add	a7,a7,a1
    8000520e:	03068713          	addi	a4,a3,48
    80005212:	973e                	add	a4,a4,a5
    80005214:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    80005218:	6398                	ld	a4,0(a5)
    8000521a:	972e                	add	a4,a4,a1
    8000521c:	01072423          	sw	a6,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    80005220:	4689                	li	a3,2
    80005222:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    80005226:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    8000522a:	010a2223          	sw	a6,4(s4)
  disk.info[idx[0]].b = b;
    8000522e:	01463423          	sd	s4,8(a2)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    80005232:	6794                	ld	a3,8(a5)
    80005234:	0026d703          	lhu	a4,2(a3)
    80005238:	8b1d                	andi	a4,a4,7
    8000523a:	0706                	slli	a4,a4,0x1
    8000523c:	96ba                	add	a3,a3,a4
    8000523e:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005242:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005246:	6798                	ld	a4,8(a5)
    80005248:	00275783          	lhu	a5,2(a4)
    8000524c:	2785                	addiw	a5,a5,1
    8000524e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005252:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005256:	100017b7          	lui	a5,0x10001
    8000525a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    8000525e:	004a2783          	lw	a5,4(s4)
    sleep(b, &disk.vdisk_lock);
    80005262:	00020917          	auipc	s2,0x20
    80005266:	2c690913          	addi	s2,s2,710 # 80025528 <disk+0x128>
  while(b->disk == 1) {
    8000526a:	4485                	li	s1,1
    8000526c:	01079a63          	bne	a5,a6,80005280 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005270:	85ca                	mv	a1,s2
    80005272:	8552                	mv	a0,s4
    80005274:	a8cfc0ef          	jal	80001500 <sleep>
  while(b->disk == 1) {
    80005278:	004a2783          	lw	a5,4(s4)
    8000527c:	fe978ae3          	beq	a5,s1,80005270 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005280:	f9042903          	lw	s2,-112(s0)
    80005284:	00290713          	addi	a4,s2,2
    80005288:	0712                	slli	a4,a4,0x4
    8000528a:	00020797          	auipc	a5,0x20
    8000528e:	17678793          	addi	a5,a5,374 # 80025400 <disk>
    80005292:	97ba                	add	a5,a5,a4
    80005294:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005298:	00020997          	auipc	s3,0x20
    8000529c:	16898993          	addi	s3,s3,360 # 80025400 <disk>
    800052a0:	00491713          	slli	a4,s2,0x4
    800052a4:	0009b783          	ld	a5,0(s3)
    800052a8:	97ba                	add	a5,a5,a4
    800052aa:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    800052ae:	854a                	mv	a0,s2
    800052b0:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    800052b4:	bafff0ef          	jal	80004e62 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    800052b8:	8885                	andi	s1,s1,1
    800052ba:	f0fd                	bnez	s1,800052a0 <virtio_disk_rw+0x1d0>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    800052bc:	00020517          	auipc	a0,0x20
    800052c0:	26c50513          	addi	a0,a0,620 # 80025528 <disk+0x128>
    800052c4:	3df000ef          	jal	80005ea2 <release>
}
    800052c8:	70a6                	ld	ra,104(sp)
    800052ca:	7406                	ld	s0,96(sp)
    800052cc:	64e6                	ld	s1,88(sp)
    800052ce:	6946                	ld	s2,80(sp)
    800052d0:	69a6                	ld	s3,72(sp)
    800052d2:	6a06                	ld	s4,64(sp)
    800052d4:	7ae2                	ld	s5,56(sp)
    800052d6:	7b42                	ld	s6,48(sp)
    800052d8:	7ba2                	ld	s7,40(sp)
    800052da:	7c02                	ld	s8,32(sp)
    800052dc:	6ce2                	ld	s9,24(sp)
    800052de:	6165                	addi	sp,sp,112
    800052e0:	8082                	ret

00000000800052e2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    800052e2:	1101                	addi	sp,sp,-32
    800052e4:	ec06                	sd	ra,24(sp)
    800052e6:	e822                	sd	s0,16(sp)
    800052e8:	e426                	sd	s1,8(sp)
    800052ea:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    800052ec:	00020497          	auipc	s1,0x20
    800052f0:	11448493          	addi	s1,s1,276 # 80025400 <disk>
    800052f4:	00020517          	auipc	a0,0x20
    800052f8:	23450513          	addi	a0,a0,564 # 80025528 <disk+0x128>
    800052fc:	30f000ef          	jal	80005e0a <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005300:	100017b7          	lui	a5,0x10001
    80005304:	53b8                	lw	a4,96(a5)
    80005306:	8b0d                	andi	a4,a4,3
    80005308:	100017b7          	lui	a5,0x10001
    8000530c:	d3f8                	sw	a4,100(a5)

  __sync_synchronize();
    8000530e:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005312:	689c                	ld	a5,16(s1)
    80005314:	0204d703          	lhu	a4,32(s1)
    80005318:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    8000531c:	04f70663          	beq	a4,a5,80005368 <virtio_disk_intr+0x86>
    __sync_synchronize();
    80005320:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005324:	6898                	ld	a4,16(s1)
    80005326:	0204d783          	lhu	a5,32(s1)
    8000532a:	8b9d                	andi	a5,a5,7
    8000532c:	078e                	slli	a5,a5,0x3
    8000532e:	97ba                	add	a5,a5,a4
    80005330:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005332:	00278713          	addi	a4,a5,2
    80005336:	0712                	slli	a4,a4,0x4
    80005338:	9726                	add	a4,a4,s1
    8000533a:	01074703          	lbu	a4,16(a4)
    8000533e:	e321                	bnez	a4,8000537e <virtio_disk_intr+0x9c>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005340:	0789                	addi	a5,a5,2
    80005342:	0792                	slli	a5,a5,0x4
    80005344:	97a6                	add	a5,a5,s1
    80005346:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005348:	00052223          	sw	zero,4(a0)
    wakeup(b);
    8000534c:	a00fc0ef          	jal	8000154c <wakeup>

    disk.used_idx += 1;
    80005350:	0204d783          	lhu	a5,32(s1)
    80005354:	2785                	addiw	a5,a5,1
    80005356:	17c2                	slli	a5,a5,0x30
    80005358:	93c1                	srli	a5,a5,0x30
    8000535a:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    8000535e:	6898                	ld	a4,16(s1)
    80005360:	00275703          	lhu	a4,2(a4)
    80005364:	faf71ee3          	bne	a4,a5,80005320 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005368:	00020517          	auipc	a0,0x20
    8000536c:	1c050513          	addi	a0,a0,448 # 80025528 <disk+0x128>
    80005370:	333000ef          	jal	80005ea2 <release>
}
    80005374:	60e2                	ld	ra,24(sp)
    80005376:	6442                	ld	s0,16(sp)
    80005378:	64a2                	ld	s1,8(sp)
    8000537a:	6105                	addi	sp,sp,32
    8000537c:	8082                	ret
      panic("virtio_disk_intr status");
    8000537e:	00002517          	auipc	a0,0x2
    80005382:	31a50513          	addi	a0,a0,794 # 80007698 <etext+0x698>
    80005386:	7c8000ef          	jal	80005b4e <panic>

000000008000538a <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000538a:	1141                	addi	sp,sp,-16
    8000538c:	e422                	sd	s0,8(sp)
    8000538e:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mie" : "=r" (x) );
    80005390:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80005394:	0207e793          	ori	a5,a5,32
  asm volatile("csrw mie, %0" : : "r" (x));
    80005398:	30479073          	csrw	mie,a5
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    8000539c:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    800053a0:	577d                	li	a4,-1
    800053a2:	177e                	slli	a4,a4,0x3f
    800053a4:	8fd9                	or	a5,a5,a4
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    800053a6:	30a79073          	csrw	0x30a,a5
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    800053aa:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    800053ae:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    800053b2:	30679073          	csrw	mcounteren,a5
  asm volatile("csrr %0, time" : "=r" (x) );
    800053b6:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    800053ba:	000f4737          	lui	a4,0xf4
    800053be:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    800053c2:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    800053c4:	14d79073          	csrw	stimecmp,a5
}
    800053c8:	6422                	ld	s0,8(sp)
    800053ca:	0141                	addi	sp,sp,16
    800053cc:	8082                	ret

00000000800053ce <start>:
{
    800053ce:	1141                	addi	sp,sp,-16
    800053d0:	e406                	sd	ra,8(sp)
    800053d2:	e022                	sd	s0,0(sp)
    800053d4:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    800053d6:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    800053da:	7779                	lui	a4,0xffffe
    800053dc:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd11e7>
    800053e0:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    800053e2:	6705                	lui	a4,0x1
    800053e4:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    800053e8:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    800053ea:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    800053ee:	ffffb797          	auipc	a5,0xffffb
    800053f2:	efa78793          	addi	a5,a5,-262 # 800002e8 <main>
    800053f6:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    800053fa:	4781                	li	a5,0
    800053fc:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80005400:	67c1                	lui	a5,0x10
    80005402:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    80005404:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    80005408:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    8000540c:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    80005410:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    80005414:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    80005418:	57fd                	li	a5,-1
    8000541a:	83a9                	srli	a5,a5,0xa
    8000541c:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    80005420:	47bd                	li	a5,15
    80005422:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    80005426:	f65ff0ef          	jal	8000538a <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    8000542a:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    8000542e:	2781                	sext.w	a5,a5
  asm volatile("mv tp, %0" : : "r" (x));
    80005430:	823e                	mv	tp,a5
  asm volatile("mret");
    80005432:	30200073          	mret
}
    80005436:	60a2                	ld	ra,8(sp)
    80005438:	6402                	ld	s0,0(sp)
    8000543a:	0141                	addi	sp,sp,16
    8000543c:	8082                	ret

000000008000543e <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    8000543e:	7119                	addi	sp,sp,-128
    80005440:	fc86                	sd	ra,120(sp)
    80005442:	f8a2                	sd	s0,112(sp)
    80005444:	f4a6                	sd	s1,104(sp)
    80005446:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    80005448:	06c05a63          	blez	a2,800054bc <consolewrite+0x7e>
    8000544c:	f0ca                	sd	s2,96(sp)
    8000544e:	ecce                	sd	s3,88(sp)
    80005450:	e8d2                	sd	s4,80(sp)
    80005452:	e4d6                	sd	s5,72(sp)
    80005454:	e0da                	sd	s6,64(sp)
    80005456:	fc5e                	sd	s7,56(sp)
    80005458:	f862                	sd	s8,48(sp)
    8000545a:	f466                	sd	s9,40(sp)
    8000545c:	8aaa                	mv	s5,a0
    8000545e:	8b2e                	mv	s6,a1
    80005460:	8a32                	mv	s4,a2
  int i = 0;
    80005462:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    80005464:	02000c13          	li	s8,32
    80005468:	02000c93          	li	s9,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    8000546c:	5bfd                	li	s7,-1
    8000546e:	a035                	j	8000549a <consolewrite+0x5c>
    if(nn > n - i)
    80005470:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80005474:	86ce                	mv	a3,s3
    80005476:	01648633          	add	a2,s1,s6
    8000547a:	85d6                	mv	a1,s5
    8000547c:	f8040513          	addi	a0,s0,-128
    80005480:	c32fc0ef          	jal	800018b2 <either_copyin>
    80005484:	03750e63          	beq	a0,s7,800054c0 <consolewrite+0x82>
      break;
    uartwrite(buf, nn);
    80005488:	85ce                	mv	a1,s3
    8000548a:	f8040513          	addi	a0,s0,-128
    8000548e:	778000ef          	jal	80005c06 <uartwrite>
    i += nn;
    80005492:	009904bb          	addw	s1,s2,s1
  while(i < n){
    80005496:	0144da63          	bge	s1,s4,800054aa <consolewrite+0x6c>
    if(nn > n - i)
    8000549a:	409a093b          	subw	s2,s4,s1
    8000549e:	0009079b          	sext.w	a5,s2
    800054a2:	fcfc57e3          	bge	s8,a5,80005470 <consolewrite+0x32>
    800054a6:	8966                	mv	s2,s9
    800054a8:	b7e1                	j	80005470 <consolewrite+0x32>
    800054aa:	7906                	ld	s2,96(sp)
    800054ac:	69e6                	ld	s3,88(sp)
    800054ae:	6a46                	ld	s4,80(sp)
    800054b0:	6aa6                	ld	s5,72(sp)
    800054b2:	6b06                	ld	s6,64(sp)
    800054b4:	7be2                	ld	s7,56(sp)
    800054b6:	7c42                	ld	s8,48(sp)
    800054b8:	7ca2                	ld	s9,40(sp)
    800054ba:	a819                	j	800054d0 <consolewrite+0x92>
  int i = 0;
    800054bc:	4481                	li	s1,0
    800054be:	a809                	j	800054d0 <consolewrite+0x92>
    800054c0:	7906                	ld	s2,96(sp)
    800054c2:	69e6                	ld	s3,88(sp)
    800054c4:	6a46                	ld	s4,80(sp)
    800054c6:	6aa6                	ld	s5,72(sp)
    800054c8:	6b06                	ld	s6,64(sp)
    800054ca:	7be2                	ld	s7,56(sp)
    800054cc:	7c42                	ld	s8,48(sp)
    800054ce:	7ca2                	ld	s9,40(sp)
  }

  return i;
}
    800054d0:	8526                	mv	a0,s1
    800054d2:	70e6                	ld	ra,120(sp)
    800054d4:	7446                	ld	s0,112(sp)
    800054d6:	74a6                	ld	s1,104(sp)
    800054d8:	6109                	addi	sp,sp,128
    800054da:	8082                	ret

00000000800054dc <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    800054dc:	711d                	addi	sp,sp,-96
    800054de:	ec86                	sd	ra,88(sp)
    800054e0:	e8a2                	sd	s0,80(sp)
    800054e2:	e4a6                	sd	s1,72(sp)
    800054e4:	e0ca                	sd	s2,64(sp)
    800054e6:	fc4e                	sd	s3,56(sp)
    800054e8:	f852                	sd	s4,48(sp)
    800054ea:	f456                	sd	s5,40(sp)
    800054ec:	f05a                	sd	s6,32(sp)
    800054ee:	1080                	addi	s0,sp,96
    800054f0:	8aaa                	mv	s5,a0
    800054f2:	8a2e                	mv	s4,a1
    800054f4:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    800054f6:	00060b1b          	sext.w	s6,a2
  acquire(&cons.lock);
    800054fa:	00028517          	auipc	a0,0x28
    800054fe:	04650513          	addi	a0,a0,70 # 8002d540 <cons>
    80005502:	109000ef          	jal	80005e0a <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    80005506:	00028497          	auipc	s1,0x28
    8000550a:	03a48493          	addi	s1,s1,58 # 8002d540 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    8000550e:	00028917          	auipc	s2,0x28
    80005512:	0ca90913          	addi	s2,s2,202 # 8002d5d8 <cons+0x98>
  while(n > 0){
    80005516:	0b305d63          	blez	s3,800055d0 <consoleread+0xf4>
    while(cons.r == cons.w){
    8000551a:	0984a783          	lw	a5,152(s1)
    8000551e:	09c4a703          	lw	a4,156(s1)
    80005522:	0af71263          	bne	a4,a5,800055c6 <consoleread+0xea>
      if(killed(myproc())){
    80005526:	967fb0ef          	jal	80000e8c <myproc>
    8000552a:	a1afc0ef          	jal	80001744 <killed>
    8000552e:	e12d                	bnez	a0,80005590 <consoleread+0xb4>
      sleep(&cons.r, &cons.lock);
    80005530:	85a6                	mv	a1,s1
    80005532:	854a                	mv	a0,s2
    80005534:	fcdfb0ef          	jal	80001500 <sleep>
    while(cons.r == cons.w){
    80005538:	0984a783          	lw	a5,152(s1)
    8000553c:	09c4a703          	lw	a4,156(s1)
    80005540:	fef703e3          	beq	a4,a5,80005526 <consoleread+0x4a>
    80005544:	ec5e                	sd	s7,24(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    80005546:	00028717          	auipc	a4,0x28
    8000554a:	ffa70713          	addi	a4,a4,-6 # 8002d540 <cons>
    8000554e:	0017869b          	addiw	a3,a5,1
    80005552:	08d72c23          	sw	a3,152(a4)
    80005556:	07f7f693          	andi	a3,a5,127
    8000555a:	9736                	add	a4,a4,a3
    8000555c:	01874703          	lbu	a4,24(a4)
    80005560:	00070b9b          	sext.w	s7,a4

    if(c == C('D')){  // end-of-file
    80005564:	4691                	li	a3,4
    80005566:	04db8663          	beq	s7,a3,800055b2 <consoleread+0xd6>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    8000556a:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    8000556e:	4685                	li	a3,1
    80005570:	faf40613          	addi	a2,s0,-81
    80005574:	85d2                	mv	a1,s4
    80005576:	8556                	mv	a0,s5
    80005578:	af0fc0ef          	jal	80001868 <either_copyout>
    8000557c:	57fd                	li	a5,-1
    8000557e:	04f50863          	beq	a0,a5,800055ce <consoleread+0xf2>
      break;

    dst++;
    80005582:	0a05                	addi	s4,s4,1
    --n;
    80005584:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    80005586:	47a9                	li	a5,10
    80005588:	04fb8d63          	beq	s7,a5,800055e2 <consoleread+0x106>
    8000558c:	6be2                	ld	s7,24(sp)
    8000558e:	b761                	j	80005516 <consoleread+0x3a>
        release(&cons.lock);
    80005590:	00028517          	auipc	a0,0x28
    80005594:	fb050513          	addi	a0,a0,-80 # 8002d540 <cons>
    80005598:	10b000ef          	jal	80005ea2 <release>
        return -1;
    8000559c:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    8000559e:	60e6                	ld	ra,88(sp)
    800055a0:	6446                	ld	s0,80(sp)
    800055a2:	64a6                	ld	s1,72(sp)
    800055a4:	6906                	ld	s2,64(sp)
    800055a6:	79e2                	ld	s3,56(sp)
    800055a8:	7a42                	ld	s4,48(sp)
    800055aa:	7aa2                	ld	s5,40(sp)
    800055ac:	7b02                	ld	s6,32(sp)
    800055ae:	6125                	addi	sp,sp,96
    800055b0:	8082                	ret
      if(n < target){
    800055b2:	0009871b          	sext.w	a4,s3
    800055b6:	01677a63          	bgeu	a4,s6,800055ca <consoleread+0xee>
        cons.r--;
    800055ba:	00028717          	auipc	a4,0x28
    800055be:	00f72f23          	sw	a5,30(a4) # 8002d5d8 <cons+0x98>
    800055c2:	6be2                	ld	s7,24(sp)
    800055c4:	a031                	j	800055d0 <consoleread+0xf4>
    800055c6:	ec5e                	sd	s7,24(sp)
    800055c8:	bfbd                	j	80005546 <consoleread+0x6a>
    800055ca:	6be2                	ld	s7,24(sp)
    800055cc:	a011                	j	800055d0 <consoleread+0xf4>
    800055ce:	6be2                	ld	s7,24(sp)
  release(&cons.lock);
    800055d0:	00028517          	auipc	a0,0x28
    800055d4:	f7050513          	addi	a0,a0,-144 # 8002d540 <cons>
    800055d8:	0cb000ef          	jal	80005ea2 <release>
  return target - n;
    800055dc:	413b053b          	subw	a0,s6,s3
    800055e0:	bf7d                	j	8000559e <consoleread+0xc2>
    800055e2:	6be2                	ld	s7,24(sp)
    800055e4:	b7f5                	j	800055d0 <consoleread+0xf4>

00000000800055e6 <consputc>:
{
    800055e6:	1141                	addi	sp,sp,-16
    800055e8:	e406                	sd	ra,8(sp)
    800055ea:	e022                	sd	s0,0(sp)
    800055ec:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    800055ee:	10000793          	li	a5,256
    800055f2:	00f50863          	beq	a0,a5,80005602 <consputc+0x1c>
    uartputc_sync(c);
    800055f6:	6a4000ef          	jal	80005c9a <uartputc_sync>
}
    800055fa:	60a2                	ld	ra,8(sp)
    800055fc:	6402                	ld	s0,0(sp)
    800055fe:	0141                	addi	sp,sp,16
    80005600:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80005602:	4521                	li	a0,8
    80005604:	696000ef          	jal	80005c9a <uartputc_sync>
    80005608:	02000513          	li	a0,32
    8000560c:	68e000ef          	jal	80005c9a <uartputc_sync>
    80005610:	4521                	li	a0,8
    80005612:	688000ef          	jal	80005c9a <uartputc_sync>
    80005616:	b7d5                	j	800055fa <consputc+0x14>

0000000080005618 <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    80005618:	1101                	addi	sp,sp,-32
    8000561a:	ec06                	sd	ra,24(sp)
    8000561c:	e822                	sd	s0,16(sp)
    8000561e:	e426                	sd	s1,8(sp)
    80005620:	1000                	addi	s0,sp,32
    80005622:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    80005624:	00028517          	auipc	a0,0x28
    80005628:	f1c50513          	addi	a0,a0,-228 # 8002d540 <cons>
    8000562c:	7de000ef          	jal	80005e0a <acquire>

  switch(c){
    80005630:	47d5                	li	a5,21
    80005632:	08f48f63          	beq	s1,a5,800056d0 <consoleintr+0xb8>
    80005636:	0297c563          	blt	a5,s1,80005660 <consoleintr+0x48>
    8000563a:	47a1                	li	a5,8
    8000563c:	0ef48463          	beq	s1,a5,80005724 <consoleintr+0x10c>
    80005640:	47c1                	li	a5,16
    80005642:	10f49563          	bne	s1,a5,8000574c <consoleintr+0x134>
  case C('P'):  // Print process list.
    procdump();
    80005646:	ab6fc0ef          	jal	800018fc <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    8000564a:	00028517          	auipc	a0,0x28
    8000564e:	ef650513          	addi	a0,a0,-266 # 8002d540 <cons>
    80005652:	051000ef          	jal	80005ea2 <release>
}
    80005656:	60e2                	ld	ra,24(sp)
    80005658:	6442                	ld	s0,16(sp)
    8000565a:	64a2                	ld	s1,8(sp)
    8000565c:	6105                	addi	sp,sp,32
    8000565e:	8082                	ret
  switch(c){
    80005660:	07f00793          	li	a5,127
    80005664:	0cf48063          	beq	s1,a5,80005724 <consoleintr+0x10c>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    80005668:	00028717          	auipc	a4,0x28
    8000566c:	ed870713          	addi	a4,a4,-296 # 8002d540 <cons>
    80005670:	0a072783          	lw	a5,160(a4)
    80005674:	09872703          	lw	a4,152(a4)
    80005678:	9f99                	subw	a5,a5,a4
    8000567a:	07f00713          	li	a4,127
    8000567e:	fcf766e3          	bltu	a4,a5,8000564a <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80005682:	47b5                	li	a5,13
    80005684:	0cf48763          	beq	s1,a5,80005752 <consoleintr+0x13a>
      consputc(c);
    80005688:	8526                	mv	a0,s1
    8000568a:	f5dff0ef          	jal	800055e6 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    8000568e:	00028797          	auipc	a5,0x28
    80005692:	eb278793          	addi	a5,a5,-334 # 8002d540 <cons>
    80005696:	0a07a683          	lw	a3,160(a5)
    8000569a:	0016871b          	addiw	a4,a3,1
    8000569e:	0007061b          	sext.w	a2,a4
    800056a2:	0ae7a023          	sw	a4,160(a5)
    800056a6:	07f6f693          	andi	a3,a3,127
    800056aa:	97b6                	add	a5,a5,a3
    800056ac:	00978c23          	sb	s1,24(a5)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    800056b0:	47a9                	li	a5,10
    800056b2:	0cf48563          	beq	s1,a5,8000577c <consoleintr+0x164>
    800056b6:	4791                	li	a5,4
    800056b8:	0cf48263          	beq	s1,a5,8000577c <consoleintr+0x164>
    800056bc:	00028797          	auipc	a5,0x28
    800056c0:	f1c7a783          	lw	a5,-228(a5) # 8002d5d8 <cons+0x98>
    800056c4:	9f1d                	subw	a4,a4,a5
    800056c6:	08000793          	li	a5,128
    800056ca:	f8f710e3          	bne	a4,a5,8000564a <consoleintr+0x32>
    800056ce:	a07d                	j	8000577c <consoleintr+0x164>
    800056d0:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    800056d2:	00028717          	auipc	a4,0x28
    800056d6:	e6e70713          	addi	a4,a4,-402 # 8002d540 <cons>
    800056da:	0a072783          	lw	a5,160(a4)
    800056de:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800056e2:	00028497          	auipc	s1,0x28
    800056e6:	e5e48493          	addi	s1,s1,-418 # 8002d540 <cons>
    while(cons.e != cons.w &&
    800056ea:	4929                	li	s2,10
    800056ec:	02f70863          	beq	a4,a5,8000571c <consoleintr+0x104>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    800056f0:	37fd                	addiw	a5,a5,-1
    800056f2:	07f7f713          	andi	a4,a5,127
    800056f6:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    800056f8:	01874703          	lbu	a4,24(a4)
    800056fc:	03270263          	beq	a4,s2,80005720 <consoleintr+0x108>
      cons.e--;
    80005700:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80005704:	10000513          	li	a0,256
    80005708:	edfff0ef          	jal	800055e6 <consputc>
    while(cons.e != cons.w &&
    8000570c:	0a04a783          	lw	a5,160(s1)
    80005710:	09c4a703          	lw	a4,156(s1)
    80005714:	fcf71ee3          	bne	a4,a5,800056f0 <consoleintr+0xd8>
    80005718:	6902                	ld	s2,0(sp)
    8000571a:	bf05                	j	8000564a <consoleintr+0x32>
    8000571c:	6902                	ld	s2,0(sp)
    8000571e:	b735                	j	8000564a <consoleintr+0x32>
    80005720:	6902                	ld	s2,0(sp)
    80005722:	b725                	j	8000564a <consoleintr+0x32>
    if(cons.e != cons.w){
    80005724:	00028717          	auipc	a4,0x28
    80005728:	e1c70713          	addi	a4,a4,-484 # 8002d540 <cons>
    8000572c:	0a072783          	lw	a5,160(a4)
    80005730:	09c72703          	lw	a4,156(a4)
    80005734:	f0f70be3          	beq	a4,a5,8000564a <consoleintr+0x32>
      cons.e--;
    80005738:	37fd                	addiw	a5,a5,-1
    8000573a:	00028717          	auipc	a4,0x28
    8000573e:	eaf72323          	sw	a5,-346(a4) # 8002d5e0 <cons+0xa0>
      consputc(BACKSPACE);
    80005742:	10000513          	li	a0,256
    80005746:	ea1ff0ef          	jal	800055e6 <consputc>
    8000574a:	b701                	j	8000564a <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    8000574c:	ee048fe3          	beqz	s1,8000564a <consoleintr+0x32>
    80005750:	bf21                	j	80005668 <consoleintr+0x50>
      consputc(c);
    80005752:	4529                	li	a0,10
    80005754:	e93ff0ef          	jal	800055e6 <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80005758:	00028797          	auipc	a5,0x28
    8000575c:	de878793          	addi	a5,a5,-536 # 8002d540 <cons>
    80005760:	0a07a703          	lw	a4,160(a5)
    80005764:	0017069b          	addiw	a3,a4,1
    80005768:	0006861b          	sext.w	a2,a3
    8000576c:	0ad7a023          	sw	a3,160(a5)
    80005770:	07f77713          	andi	a4,a4,127
    80005774:	97ba                	add	a5,a5,a4
    80005776:	4729                	li	a4,10
    80005778:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000577c:	00028797          	auipc	a5,0x28
    80005780:	e6c7a023          	sw	a2,-416(a5) # 8002d5dc <cons+0x9c>
        wakeup(&cons.r);
    80005784:	00028517          	auipc	a0,0x28
    80005788:	e5450513          	addi	a0,a0,-428 # 8002d5d8 <cons+0x98>
    8000578c:	dc1fb0ef          	jal	8000154c <wakeup>
    80005790:	bd6d                	j	8000564a <consoleintr+0x32>

0000000080005792 <consoleinit>:

void
consoleinit(void)
{
    80005792:	1141                	addi	sp,sp,-16
    80005794:	e406                	sd	ra,8(sp)
    80005796:	e022                	sd	s0,0(sp)
    80005798:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    8000579a:	00002597          	auipc	a1,0x2
    8000579e:	f1658593          	addi	a1,a1,-234 # 800076b0 <etext+0x6b0>
    800057a2:	00028517          	auipc	a0,0x28
    800057a6:	d9e50513          	addi	a0,a0,-610 # 8002d540 <cons>
    800057aa:	5e0000ef          	jal	80005d8a <initlock>

  uartinit();
    800057ae:	400000ef          	jal	80005bae <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    800057b2:	0001f797          	auipc	a5,0x1f
    800057b6:	bf678793          	addi	a5,a5,-1034 # 800243a8 <devsw>
    800057ba:	00000717          	auipc	a4,0x0
    800057be:	d2270713          	addi	a4,a4,-734 # 800054dc <consoleread>
    800057c2:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    800057c4:	00000717          	auipc	a4,0x0
    800057c8:	c7a70713          	addi	a4,a4,-902 # 8000543e <consolewrite>
    800057cc:	ef98                	sd	a4,24(a5)
}
    800057ce:	60a2                	ld	ra,8(sp)
    800057d0:	6402                	ld	s0,0(sp)
    800057d2:	0141                	addi	sp,sp,16
    800057d4:	8082                	ret

00000000800057d6 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    800057d6:	7139                	addi	sp,sp,-64
    800057d8:	fc06                	sd	ra,56(sp)
    800057da:	f822                	sd	s0,48(sp)
    800057dc:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    800057de:	c219                	beqz	a2,800057e4 <printint+0xe>
    800057e0:	08054063          	bltz	a0,80005860 <printint+0x8a>
    x = -xx;
  else
    x = xx;
    800057e4:	4881                	li	a7,0
    800057e6:	fc840693          	addi	a3,s0,-56

  i = 0;
    800057ea:	4781                	li	a5,0
  do {
    buf[i++] = digits[x % base];
    800057ec:	00002617          	auipc	a2,0x2
    800057f0:	02c60613          	addi	a2,a2,44 # 80007818 <digits>
    800057f4:	883e                	mv	a6,a5
    800057f6:	2785                	addiw	a5,a5,1
    800057f8:	02b57733          	remu	a4,a0,a1
    800057fc:	9732                	add	a4,a4,a2
    800057fe:	00074703          	lbu	a4,0(a4)
    80005802:	00e68023          	sb	a4,0(a3)
  } while((x /= base) != 0);
    80005806:	872a                	mv	a4,a0
    80005808:	02b55533          	divu	a0,a0,a1
    8000580c:	0685                	addi	a3,a3,1
    8000580e:	feb773e3          	bgeu	a4,a1,800057f4 <printint+0x1e>

  if(sign)
    80005812:	00088a63          	beqz	a7,80005826 <printint+0x50>
    buf[i++] = '-';
    80005816:	1781                	addi	a5,a5,-32
    80005818:	97a2                	add	a5,a5,s0
    8000581a:	02d00713          	li	a4,45
    8000581e:	fee78423          	sb	a4,-24(a5)
    80005822:	0028079b          	addiw	a5,a6,2

  while(--i >= 0)
    80005826:	02f05963          	blez	a5,80005858 <printint+0x82>
    8000582a:	f426                	sd	s1,40(sp)
    8000582c:	f04a                	sd	s2,32(sp)
    8000582e:	fc840713          	addi	a4,s0,-56
    80005832:	00f704b3          	add	s1,a4,a5
    80005836:	fff70913          	addi	s2,a4,-1
    8000583a:	993e                	add	s2,s2,a5
    8000583c:	37fd                	addiw	a5,a5,-1
    8000583e:	1782                	slli	a5,a5,0x20
    80005840:	9381                	srli	a5,a5,0x20
    80005842:	40f90933          	sub	s2,s2,a5
    consputc(buf[i]);
    80005846:	fff4c503          	lbu	a0,-1(s1)
    8000584a:	d9dff0ef          	jal	800055e6 <consputc>
  while(--i >= 0)
    8000584e:	14fd                	addi	s1,s1,-1
    80005850:	ff249be3          	bne	s1,s2,80005846 <printint+0x70>
    80005854:	74a2                	ld	s1,40(sp)
    80005856:	7902                	ld	s2,32(sp)
}
    80005858:	70e2                	ld	ra,56(sp)
    8000585a:	7442                	ld	s0,48(sp)
    8000585c:	6121                	addi	sp,sp,64
    8000585e:	8082                	ret
    x = -xx;
    80005860:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    80005864:	4885                	li	a7,1
    x = -xx;
    80005866:	b741                	j	800057e6 <printint+0x10>

0000000080005868 <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    80005868:	7131                	addi	sp,sp,-192
    8000586a:	fc86                	sd	ra,120(sp)
    8000586c:	f8a2                	sd	s0,112(sp)
    8000586e:	e8d2                	sd	s4,80(sp)
    80005870:	0100                	addi	s0,sp,128
    80005872:	8a2a                	mv	s4,a0
    80005874:	e40c                	sd	a1,8(s0)
    80005876:	e810                	sd	a2,16(s0)
    80005878:	ec14                	sd	a3,24(s0)
    8000587a:	f018                	sd	a4,32(s0)
    8000587c:	f41c                	sd	a5,40(s0)
    8000587e:	03043823          	sd	a6,48(s0)
    80005882:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80005886:	00005797          	auipc	a5,0x5
    8000588a:	a7a7a783          	lw	a5,-1414(a5) # 8000a300 <panicking>
    8000588e:	c3a1                	beqz	a5,800058ce <printf+0x66>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80005890:	00840793          	addi	a5,s0,8
    80005894:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80005898:	000a4503          	lbu	a0,0(s4)
    8000589c:	28050763          	beqz	a0,80005b2a <printf+0x2c2>
    800058a0:	f4a6                	sd	s1,104(sp)
    800058a2:	f0ca                	sd	s2,96(sp)
    800058a4:	ecce                	sd	s3,88(sp)
    800058a6:	e4d6                	sd	s5,72(sp)
    800058a8:	e0da                	sd	s6,64(sp)
    800058aa:	f862                	sd	s8,48(sp)
    800058ac:	f466                	sd	s9,40(sp)
    800058ae:	f06a                	sd	s10,32(sp)
    800058b0:	ec6e                	sd	s11,24(sp)
    800058b2:	4981                	li	s3,0
    if(cx != '%'){
    800058b4:	02500a93          	li	s5,37
    i++;
    c0 = fmt[i+0] & 0xff;
    c1 = c2 = 0;
    if(c0) c1 = fmt[i+1] & 0xff;
    if(c1) c2 = fmt[i+2] & 0xff;
    if(c0 == 'd'){
    800058b8:	06400b13          	li	s6,100
      printint(va_arg(ap, int), 10, 1);
    } else if(c0 == 'l' && c1 == 'd'){
    800058bc:	06c00c13          	li	s8,108
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    800058c0:	07500c93          	li	s9,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    800058c4:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    800058c8:	07000d93          	li	s11,112
    800058cc:	a01d                	j	800058f2 <printf+0x8a>
    acquire(&pr.lock);
    800058ce:	00028517          	auipc	a0,0x28
    800058d2:	d1a50513          	addi	a0,a0,-742 # 8002d5e8 <pr>
    800058d6:	534000ef          	jal	80005e0a <acquire>
    800058da:	bf5d                	j	80005890 <printf+0x28>
      consputc(cx);
    800058dc:	d0bff0ef          	jal	800055e6 <consputc>
      continue;
    800058e0:	84ce                	mv	s1,s3
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    800058e2:	0014899b          	addiw	s3,s1,1
    800058e6:	013a07b3          	add	a5,s4,s3
    800058ea:	0007c503          	lbu	a0,0(a5)
    800058ee:	20050b63          	beqz	a0,80005b04 <printf+0x29c>
    if(cx != '%'){
    800058f2:	ff5515e3          	bne	a0,s5,800058dc <printf+0x74>
    i++;
    800058f6:	0019849b          	addiw	s1,s3,1
    c0 = fmt[i+0] & 0xff;
    800058fa:	009a07b3          	add	a5,s4,s1
    800058fe:	0007c903          	lbu	s2,0(a5)
    if(c0) c1 = fmt[i+1] & 0xff;
    80005902:	20090b63          	beqz	s2,80005b18 <printf+0x2b0>
    80005906:	0017c783          	lbu	a5,1(a5)
    c1 = c2 = 0;
    8000590a:	86be                	mv	a3,a5
    if(c1) c2 = fmt[i+2] & 0xff;
    8000590c:	c789                	beqz	a5,80005916 <printf+0xae>
    8000590e:	009a0733          	add	a4,s4,s1
    80005912:	00274683          	lbu	a3,2(a4)
    if(c0 == 'd'){
    80005916:	03690963          	beq	s2,s6,80005948 <printf+0xe0>
    } else if(c0 == 'l' && c1 == 'd'){
    8000591a:	05890363          	beq	s2,s8,80005960 <printf+0xf8>
    } else if(c0 == 'u'){
    8000591e:	0d990663          	beq	s2,s9,800059ea <printf+0x182>
    } else if(c0 == 'x'){
    80005922:	11a90d63          	beq	s2,s10,80005a3c <printf+0x1d4>
    } else if(c0 == 'p'){
    80005926:	15b90663          	beq	s2,s11,80005a72 <printf+0x20a>
      printptr(va_arg(ap, uint64));
    } else if(c0 == 'c'){
    8000592a:	06300793          	li	a5,99
    8000592e:	18f90563          	beq	s2,a5,80005ab8 <printf+0x250>
      consputc(va_arg(ap, uint));
    } else if(c0 == 's'){
    80005932:	07300793          	li	a5,115
    80005936:	18f90b63          	beq	s2,a5,80005acc <printf+0x264>
      if((s = va_arg(ap, char*)) == 0)
        s = "(null)";
      for(; *s; s++)
        consputc(*s);
    } else if(c0 == '%'){
    8000593a:	03591b63          	bne	s2,s5,80005970 <printf+0x108>
      consputc('%');
    8000593e:	02500513          	li	a0,37
    80005942:	ca5ff0ef          	jal	800055e6 <consputc>
    80005946:	bf71                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, int), 10, 1);
    80005948:	f8843783          	ld	a5,-120(s0)
    8000594c:	00878713          	addi	a4,a5,8
    80005950:	f8e43423          	sd	a4,-120(s0)
    80005954:	4605                	li	a2,1
    80005956:	45a9                	li	a1,10
    80005958:	4388                	lw	a0,0(a5)
    8000595a:	e7dff0ef          	jal	800057d6 <printint>
    8000595e:	b751                	j	800058e2 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'd'){
    80005960:	01678f63          	beq	a5,s6,8000597e <printf+0x116>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    80005964:	03878b63          	beq	a5,s8,8000599a <printf+0x132>
    } else if(c0 == 'l' && c1 == 'u'){
    80005968:	09978e63          	beq	a5,s9,80005a04 <printf+0x19c>
    } else if(c0 == 'l' && c1 == 'x'){
    8000596c:	0fa78563          	beq	a5,s10,80005a56 <printf+0x1ee>
    } else if(c0 == 0){
      break;
    } else {
      // Print unknown % sequence to draw attention.
      consputc('%');
    80005970:	8556                	mv	a0,s5
    80005972:	c75ff0ef          	jal	800055e6 <consputc>
      consputc(c0);
    80005976:	854a                	mv	a0,s2
    80005978:	c6fff0ef          	jal	800055e6 <consputc>
    8000597c:	b79d                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    8000597e:	f8843783          	ld	a5,-120(s0)
    80005982:	00878713          	addi	a4,a5,8
    80005986:	f8e43423          	sd	a4,-120(s0)
    8000598a:	4605                	li	a2,1
    8000598c:	45a9                	li	a1,10
    8000598e:	6388                	ld	a0,0(a5)
    80005990:	e47ff0ef          	jal	800057d6 <printint>
      i += 1;
    80005994:	0029849b          	addiw	s1,s3,2
    80005998:	b7a9                	j	800058e2 <printf+0x7a>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    8000599a:	06400793          	li	a5,100
    8000599e:	02f68863          	beq	a3,a5,800059ce <printf+0x166>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    800059a2:	07500793          	li	a5,117
    800059a6:	06f68d63          	beq	a3,a5,80005a20 <printf+0x1b8>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    800059aa:	07800793          	li	a5,120
    800059ae:	fcf691e3          	bne	a3,a5,80005970 <printf+0x108>
      printint(va_arg(ap, uint64), 16, 0);
    800059b2:	f8843783          	ld	a5,-120(s0)
    800059b6:	00878713          	addi	a4,a5,8
    800059ba:	f8e43423          	sd	a4,-120(s0)
    800059be:	4601                	li	a2,0
    800059c0:	45c1                	li	a1,16
    800059c2:	6388                	ld	a0,0(a5)
    800059c4:	e13ff0ef          	jal	800057d6 <printint>
      i += 2;
    800059c8:	0039849b          	addiw	s1,s3,3
    800059cc:	bf19                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 1);
    800059ce:	f8843783          	ld	a5,-120(s0)
    800059d2:	00878713          	addi	a4,a5,8
    800059d6:	f8e43423          	sd	a4,-120(s0)
    800059da:	4605                	li	a2,1
    800059dc:	45a9                	li	a1,10
    800059de:	6388                	ld	a0,0(a5)
    800059e0:	df7ff0ef          	jal	800057d6 <printint>
      i += 2;
    800059e4:	0039849b          	addiw	s1,s3,3
    800059e8:	bded                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint32), 10, 0);
    800059ea:	f8843783          	ld	a5,-120(s0)
    800059ee:	00878713          	addi	a4,a5,8
    800059f2:	f8e43423          	sd	a4,-120(s0)
    800059f6:	4601                	li	a2,0
    800059f8:	45a9                	li	a1,10
    800059fa:	0007e503          	lwu	a0,0(a5)
    800059fe:	dd9ff0ef          	jal	800057d6 <printint>
    80005a02:	b5c5                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80005a04:	f8843783          	ld	a5,-120(s0)
    80005a08:	00878713          	addi	a4,a5,8
    80005a0c:	f8e43423          	sd	a4,-120(s0)
    80005a10:	4601                	li	a2,0
    80005a12:	45a9                	li	a1,10
    80005a14:	6388                	ld	a0,0(a5)
    80005a16:	dc1ff0ef          	jal	800057d6 <printint>
      i += 1;
    80005a1a:	0029849b          	addiw	s1,s3,2
    80005a1e:	b5d1                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint64), 10, 0);
    80005a20:	f8843783          	ld	a5,-120(s0)
    80005a24:	00878713          	addi	a4,a5,8
    80005a28:	f8e43423          	sd	a4,-120(s0)
    80005a2c:	4601                	li	a2,0
    80005a2e:	45a9                	li	a1,10
    80005a30:	6388                	ld	a0,0(a5)
    80005a32:	da5ff0ef          	jal	800057d6 <printint>
      i += 2;
    80005a36:	0039849b          	addiw	s1,s3,3
    80005a3a:	b565                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint32), 16, 0);
    80005a3c:	f8843783          	ld	a5,-120(s0)
    80005a40:	00878713          	addi	a4,a5,8
    80005a44:	f8e43423          	sd	a4,-120(s0)
    80005a48:	4601                	li	a2,0
    80005a4a:	45c1                	li	a1,16
    80005a4c:	0007e503          	lwu	a0,0(a5)
    80005a50:	d87ff0ef          	jal	800057d6 <printint>
    80005a54:	b579                	j	800058e2 <printf+0x7a>
      printint(va_arg(ap, uint64), 16, 0);
    80005a56:	f8843783          	ld	a5,-120(s0)
    80005a5a:	00878713          	addi	a4,a5,8
    80005a5e:	f8e43423          	sd	a4,-120(s0)
    80005a62:	4601                	li	a2,0
    80005a64:	45c1                	li	a1,16
    80005a66:	6388                	ld	a0,0(a5)
    80005a68:	d6fff0ef          	jal	800057d6 <printint>
      i += 1;
    80005a6c:	0029849b          	addiw	s1,s3,2
    80005a70:	bd8d                	j	800058e2 <printf+0x7a>
    80005a72:	fc5e                	sd	s7,56(sp)
      printptr(va_arg(ap, uint64));
    80005a74:	f8843783          	ld	a5,-120(s0)
    80005a78:	00878713          	addi	a4,a5,8
    80005a7c:	f8e43423          	sd	a4,-120(s0)
    80005a80:	0007b983          	ld	s3,0(a5)
  consputc('0');
    80005a84:	03000513          	li	a0,48
    80005a88:	b5fff0ef          	jal	800055e6 <consputc>
  consputc('x');
    80005a8c:	07800513          	li	a0,120
    80005a90:	b57ff0ef          	jal	800055e6 <consputc>
    80005a94:	4941                	li	s2,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    80005a96:	00002b97          	auipc	s7,0x2
    80005a9a:	d82b8b93          	addi	s7,s7,-638 # 80007818 <digits>
    80005a9e:	03c9d793          	srli	a5,s3,0x3c
    80005aa2:	97de                	add	a5,a5,s7
    80005aa4:	0007c503          	lbu	a0,0(a5)
    80005aa8:	b3fff0ef          	jal	800055e6 <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    80005aac:	0992                	slli	s3,s3,0x4
    80005aae:	397d                	addiw	s2,s2,-1
    80005ab0:	fe0917e3          	bnez	s2,80005a9e <printf+0x236>
    80005ab4:	7be2                	ld	s7,56(sp)
    80005ab6:	b535                	j	800058e2 <printf+0x7a>
      consputc(va_arg(ap, uint));
    80005ab8:	f8843783          	ld	a5,-120(s0)
    80005abc:	00878713          	addi	a4,a5,8
    80005ac0:	f8e43423          	sd	a4,-120(s0)
    80005ac4:	4388                	lw	a0,0(a5)
    80005ac6:	b21ff0ef          	jal	800055e6 <consputc>
    80005aca:	bd21                	j	800058e2 <printf+0x7a>
      if((s = va_arg(ap, char*)) == 0)
    80005acc:	f8843783          	ld	a5,-120(s0)
    80005ad0:	00878713          	addi	a4,a5,8
    80005ad4:	f8e43423          	sd	a4,-120(s0)
    80005ad8:	0007b903          	ld	s2,0(a5)
    80005adc:	00090d63          	beqz	s2,80005af6 <printf+0x28e>
      for(; *s; s++)
    80005ae0:	00094503          	lbu	a0,0(s2)
    80005ae4:	de050fe3          	beqz	a0,800058e2 <printf+0x7a>
        consputc(*s);
    80005ae8:	affff0ef          	jal	800055e6 <consputc>
      for(; *s; s++)
    80005aec:	0905                	addi	s2,s2,1
    80005aee:	00094503          	lbu	a0,0(s2)
    80005af2:	f97d                	bnez	a0,80005ae8 <printf+0x280>
    80005af4:	b3fd                	j	800058e2 <printf+0x7a>
        s = "(null)";
    80005af6:	00002917          	auipc	s2,0x2
    80005afa:	bc290913          	addi	s2,s2,-1086 # 800076b8 <etext+0x6b8>
      for(; *s; s++)
    80005afe:	02800513          	li	a0,40
    80005b02:	b7dd                	j	80005ae8 <printf+0x280>
    80005b04:	74a6                	ld	s1,104(sp)
    80005b06:	7906                	ld	s2,96(sp)
    80005b08:	69e6                	ld	s3,88(sp)
    80005b0a:	6aa6                	ld	s5,72(sp)
    80005b0c:	6b06                	ld	s6,64(sp)
    80005b0e:	7c42                	ld	s8,48(sp)
    80005b10:	7ca2                	ld	s9,40(sp)
    80005b12:	7d02                	ld	s10,32(sp)
    80005b14:	6de2                	ld	s11,24(sp)
    80005b16:	a811                	j	80005b2a <printf+0x2c2>
    80005b18:	74a6                	ld	s1,104(sp)
    80005b1a:	7906                	ld	s2,96(sp)
    80005b1c:	69e6                	ld	s3,88(sp)
    80005b1e:	6aa6                	ld	s5,72(sp)
    80005b20:	6b06                	ld	s6,64(sp)
    80005b22:	7c42                	ld	s8,48(sp)
    80005b24:	7ca2                	ld	s9,40(sp)
    80005b26:	7d02                	ld	s10,32(sp)
    80005b28:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    80005b2a:	00004797          	auipc	a5,0x4
    80005b2e:	7d67a783          	lw	a5,2006(a5) # 8000a300 <panicking>
    80005b32:	c799                	beqz	a5,80005b40 <printf+0x2d8>
    release(&pr.lock);

  return 0;
}
    80005b34:	4501                	li	a0,0
    80005b36:	70e6                	ld	ra,120(sp)
    80005b38:	7446                	ld	s0,112(sp)
    80005b3a:	6a46                	ld	s4,80(sp)
    80005b3c:	6129                	addi	sp,sp,192
    80005b3e:	8082                	ret
    release(&pr.lock);
    80005b40:	00028517          	auipc	a0,0x28
    80005b44:	aa850513          	addi	a0,a0,-1368 # 8002d5e8 <pr>
    80005b48:	35a000ef          	jal	80005ea2 <release>
  return 0;
    80005b4c:	b7e5                	j	80005b34 <printf+0x2cc>

0000000080005b4e <panic>:

void
panic(char *s)
{
    80005b4e:	1101                	addi	sp,sp,-32
    80005b50:	ec06                	sd	ra,24(sp)
    80005b52:	e822                	sd	s0,16(sp)
    80005b54:	e426                	sd	s1,8(sp)
    80005b56:	e04a                	sd	s2,0(sp)
    80005b58:	1000                	addi	s0,sp,32
    80005b5a:	84aa                	mv	s1,a0
  panicking = 1;
    80005b5c:	4905                	li	s2,1
    80005b5e:	00004797          	auipc	a5,0x4
    80005b62:	7b27a123          	sw	s2,1954(a5) # 8000a300 <panicking>
  printf("panic: ");
    80005b66:	00002517          	auipc	a0,0x2
    80005b6a:	b5a50513          	addi	a0,a0,-1190 # 800076c0 <etext+0x6c0>
    80005b6e:	cfbff0ef          	jal	80005868 <printf>
  printf("%s\n", s);
    80005b72:	85a6                	mv	a1,s1
    80005b74:	00002517          	auipc	a0,0x2
    80005b78:	b5450513          	addi	a0,a0,-1196 # 800076c8 <etext+0x6c8>
    80005b7c:	cedff0ef          	jal	80005868 <printf>
  panicked = 1; // freeze uart output from other CPUs
    80005b80:	00004797          	auipc	a5,0x4
    80005b84:	7727ae23          	sw	s2,1916(a5) # 8000a2fc <panicked>
  for(;;)
    80005b88:	a001                	j	80005b88 <panic+0x3a>

0000000080005b8a <printfinit>:
    ;
}

void
printfinit(void)
{
    80005b8a:	1141                	addi	sp,sp,-16
    80005b8c:	e406                	sd	ra,8(sp)
    80005b8e:	e022                	sd	s0,0(sp)
    80005b90:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80005b92:	00002597          	auipc	a1,0x2
    80005b96:	b3e58593          	addi	a1,a1,-1218 # 800076d0 <etext+0x6d0>
    80005b9a:	00028517          	auipc	a0,0x28
    80005b9e:	a4e50513          	addi	a0,a0,-1458 # 8002d5e8 <pr>
    80005ba2:	1e8000ef          	jal	80005d8a <initlock>
}
    80005ba6:	60a2                	ld	ra,8(sp)
    80005ba8:	6402                	ld	s0,0(sp)
    80005baa:	0141                	addi	sp,sp,16
    80005bac:	8082                	ret

0000000080005bae <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80005bae:	1141                	addi	sp,sp,-16
    80005bb0:	e406                	sd	ra,8(sp)
    80005bb2:	e022                	sd	s0,0(sp)
    80005bb4:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    80005bb6:	100007b7          	lui	a5,0x10000
    80005bba:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80005bbe:	10000737          	lui	a4,0x10000
    80005bc2:	f8000693          	li	a3,-128
    80005bc6:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    80005bca:	468d                	li	a3,3
    80005bcc:	10000637          	lui	a2,0x10000
    80005bd0:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    80005bd4:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    80005bd8:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    80005bdc:	10000737          	lui	a4,0x10000
    80005be0:	461d                	li	a2,7
    80005be2:	00c70123          	sb	a2,2(a4) # 10000002 <_entry-0x6ffffffe>

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    80005be6:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    80005bea:	00002597          	auipc	a1,0x2
    80005bee:	aee58593          	addi	a1,a1,-1298 # 800076d8 <etext+0x6d8>
    80005bf2:	00028517          	auipc	a0,0x28
    80005bf6:	a0e50513          	addi	a0,a0,-1522 # 8002d600 <tx_lock>
    80005bfa:	190000ef          	jal	80005d8a <initlock>
}
    80005bfe:	60a2                	ld	ra,8(sp)
    80005c00:	6402                	ld	s0,0(sp)
    80005c02:	0141                	addi	sp,sp,16
    80005c04:	8082                	ret

0000000080005c06 <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    80005c06:	715d                	addi	sp,sp,-80
    80005c08:	e486                	sd	ra,72(sp)
    80005c0a:	e0a2                	sd	s0,64(sp)
    80005c0c:	fc26                	sd	s1,56(sp)
    80005c0e:	ec56                	sd	s5,24(sp)
    80005c10:	0880                	addi	s0,sp,80
    80005c12:	8aaa                	mv	s5,a0
    80005c14:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    80005c16:	00028517          	auipc	a0,0x28
    80005c1a:	9ea50513          	addi	a0,a0,-1558 # 8002d600 <tx_lock>
    80005c1e:	1ec000ef          	jal	80005e0a <acquire>

  int i = 0;
  while(i < n){ 
    80005c22:	06905063          	blez	s1,80005c82 <uartwrite+0x7c>
    80005c26:	f84a                	sd	s2,48(sp)
    80005c28:	f44e                	sd	s3,40(sp)
    80005c2a:	f052                	sd	s4,32(sp)
    80005c2c:	e85a                	sd	s6,16(sp)
    80005c2e:	e45e                	sd	s7,8(sp)
    80005c30:	8a56                	mv	s4,s5
    80005c32:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    80005c34:	00004497          	auipc	s1,0x4
    80005c38:	6d448493          	addi	s1,s1,1748 # 8000a308 <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80005c3c:	00028997          	auipc	s3,0x28
    80005c40:	9c498993          	addi	s3,s3,-1596 # 8002d600 <tx_lock>
    80005c44:	00004917          	auipc	s2,0x4
    80005c48:	6c090913          	addi	s2,s2,1728 # 8000a304 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    80005c4c:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80005c50:	4b05                	li	s6,1
    80005c52:	a005                	j	80005c72 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    80005c54:	85ce                	mv	a1,s3
    80005c56:	854a                	mv	a0,s2
    80005c58:	8a9fb0ef          	jal	80001500 <sleep>
    while(tx_busy != 0){
    80005c5c:	409c                	lw	a5,0(s1)
    80005c5e:	fbfd                	bnez	a5,80005c54 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80005c60:	000a4783          	lbu	a5,0(s4)
    80005c64:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    80005c68:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    80005c6c:	0a05                	addi	s4,s4,1
    80005c6e:	015a0563          	beq	s4,s5,80005c78 <uartwrite+0x72>
    while(tx_busy != 0){
    80005c72:	409c                	lw	a5,0(s1)
    80005c74:	f3e5                	bnez	a5,80005c54 <uartwrite+0x4e>
    80005c76:	b7ed                	j	80005c60 <uartwrite+0x5a>
    80005c78:	7942                	ld	s2,48(sp)
    80005c7a:	79a2                	ld	s3,40(sp)
    80005c7c:	7a02                	ld	s4,32(sp)
    80005c7e:	6b42                	ld	s6,16(sp)
    80005c80:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80005c82:	00028517          	auipc	a0,0x28
    80005c86:	97e50513          	addi	a0,a0,-1666 # 8002d600 <tx_lock>
    80005c8a:	218000ef          	jal	80005ea2 <release>
}
    80005c8e:	60a6                	ld	ra,72(sp)
    80005c90:	6406                	ld	s0,64(sp)
    80005c92:	74e2                	ld	s1,56(sp)
    80005c94:	6ae2                	ld	s5,24(sp)
    80005c96:	6161                	addi	sp,sp,80
    80005c98:	8082                	ret

0000000080005c9a <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    80005c9a:	1101                	addi	sp,sp,-32
    80005c9c:	ec06                	sd	ra,24(sp)
    80005c9e:	e822                	sd	s0,16(sp)
    80005ca0:	e426                	sd	s1,8(sp)
    80005ca2:	1000                	addi	s0,sp,32
    80005ca4:	84aa                	mv	s1,a0
  if(panicking == 0)
    80005ca6:	00004797          	auipc	a5,0x4
    80005caa:	65a7a783          	lw	a5,1626(a5) # 8000a300 <panicking>
    80005cae:	cf95                	beqz	a5,80005cea <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80005cb0:	00004797          	auipc	a5,0x4
    80005cb4:	64c7a783          	lw	a5,1612(a5) # 8000a2fc <panicked>
    80005cb8:	ef85                	bnez	a5,80005cf0 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    80005cba:	10000737          	lui	a4,0x10000
    80005cbe:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80005cc0:	00074783          	lbu	a5,0(a4)
    80005cc4:	0207f793          	andi	a5,a5,32
    80005cc8:	dfe5                	beqz	a5,80005cc0 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    80005cca:	0ff4f513          	zext.b	a0,s1
    80005cce:	100007b7          	lui	a5,0x10000
    80005cd2:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    80005cd6:	00004797          	auipc	a5,0x4
    80005cda:	62a7a783          	lw	a5,1578(a5) # 8000a300 <panicking>
    80005cde:	cb91                	beqz	a5,80005cf2 <uartputc_sync+0x58>
    pop_off();
}
    80005ce0:	60e2                	ld	ra,24(sp)
    80005ce2:	6442                	ld	s0,16(sp)
    80005ce4:	64a2                	ld	s1,8(sp)
    80005ce6:	6105                	addi	sp,sp,32
    80005ce8:	8082                	ret
    push_off();
    80005cea:	0e0000ef          	jal	80005dca <push_off>
    80005cee:	b7c9                	j	80005cb0 <uartputc_sync+0x16>
    for(;;)
    80005cf0:	a001                	j	80005cf0 <uartputc_sync+0x56>
    pop_off();
    80005cf2:	15c000ef          	jal	80005e4e <pop_off>
}
    80005cf6:	b7ed                	j	80005ce0 <uartputc_sync+0x46>

0000000080005cf8 <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    80005cf8:	1141                	addi	sp,sp,-16
    80005cfa:	e422                	sd	s0,8(sp)
    80005cfc:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    80005cfe:	100007b7          	lui	a5,0x10000
    80005d02:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80005d04:	0007c783          	lbu	a5,0(a5)
    80005d08:	8b85                	andi	a5,a5,1
    80005d0a:	cb81                	beqz	a5,80005d1a <uartgetc+0x22>
    // input data is ready.
    return ReadReg(RHR);
    80005d0c:	100007b7          	lui	a5,0x10000
    80005d10:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    80005d14:	6422                	ld	s0,8(sp)
    80005d16:	0141                	addi	sp,sp,16
    80005d18:	8082                	ret
    return -1;
    80005d1a:	557d                	li	a0,-1
    80005d1c:	bfe5                	j	80005d14 <uartgetc+0x1c>

0000000080005d1e <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    80005d1e:	1101                	addi	sp,sp,-32
    80005d20:	ec06                	sd	ra,24(sp)
    80005d22:	e822                	sd	s0,16(sp)
    80005d24:	e426                	sd	s1,8(sp)
    80005d26:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    80005d28:	100007b7          	lui	a5,0x10000
    80005d2c:	0789                	addi	a5,a5,2 # 10000002 <_entry-0x6ffffffe>
    80005d2e:	0007c783          	lbu	a5,0(a5)

  acquire(&tx_lock);
    80005d32:	00028517          	auipc	a0,0x28
    80005d36:	8ce50513          	addi	a0,a0,-1842 # 8002d600 <tx_lock>
    80005d3a:	0d0000ef          	jal	80005e0a <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    80005d3e:	100007b7          	lui	a5,0x10000
    80005d42:	0795                	addi	a5,a5,5 # 10000005 <_entry-0x6ffffffb>
    80005d44:	0007c783          	lbu	a5,0(a5)
    80005d48:	0207f793          	andi	a5,a5,32
    80005d4c:	eb89                	bnez	a5,80005d5e <uartintr+0x40>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80005d4e:	00028517          	auipc	a0,0x28
    80005d52:	8b250513          	addi	a0,a0,-1870 # 8002d600 <tx_lock>
    80005d56:	14c000ef          	jal	80005ea2 <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80005d5a:	54fd                	li	s1,-1
    80005d5c:	a831                	j	80005d78 <uartintr+0x5a>
    tx_busy = 0;
    80005d5e:	00004797          	auipc	a5,0x4
    80005d62:	5a07a523          	sw	zero,1450(a5) # 8000a308 <tx_busy>
    wakeup(&tx_chan);
    80005d66:	00004517          	auipc	a0,0x4
    80005d6a:	59e50513          	addi	a0,a0,1438 # 8000a304 <tx_chan>
    80005d6e:	fdefb0ef          	jal	8000154c <wakeup>
    80005d72:	bff1                	j	80005d4e <uartintr+0x30>
      break;
    consoleintr(c);
    80005d74:	8a5ff0ef          	jal	80005618 <consoleintr>
    int c = uartgetc();
    80005d78:	f81ff0ef          	jal	80005cf8 <uartgetc>
    if(c == -1)
    80005d7c:	fe951ce3          	bne	a0,s1,80005d74 <uartintr+0x56>
  }
}
    80005d80:	60e2                	ld	ra,24(sp)
    80005d82:	6442                	ld	s0,16(sp)
    80005d84:	64a2                	ld	s1,8(sp)
    80005d86:	6105                	addi	sp,sp,32
    80005d88:	8082                	ret

0000000080005d8a <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80005d8a:	1141                	addi	sp,sp,-16
    80005d8c:	e422                	sd	s0,8(sp)
    80005d8e:	0800                	addi	s0,sp,16
  lk->name = name;
    80005d90:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80005d92:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80005d96:	00053823          	sd	zero,16(a0)
}
    80005d9a:	6422                	ld	s0,8(sp)
    80005d9c:	0141                	addi	sp,sp,16
    80005d9e:	8082                	ret

0000000080005da0 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80005da0:	411c                	lw	a5,0(a0)
    80005da2:	e399                	bnez	a5,80005da8 <holding+0x8>
    80005da4:	4501                	li	a0,0
  return r;
}
    80005da6:	8082                	ret
{
    80005da8:	1101                	addi	sp,sp,-32
    80005daa:	ec06                	sd	ra,24(sp)
    80005dac:	e822                	sd	s0,16(sp)
    80005dae:	e426                	sd	s1,8(sp)
    80005db0:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80005db2:	6904                	ld	s1,16(a0)
    80005db4:	8bcfb0ef          	jal	80000e70 <mycpu>
    80005db8:	40a48533          	sub	a0,s1,a0
    80005dbc:	00153513          	seqz	a0,a0
}
    80005dc0:	60e2                	ld	ra,24(sp)
    80005dc2:	6442                	ld	s0,16(sp)
    80005dc4:	64a2                	ld	s1,8(sp)
    80005dc6:	6105                	addi	sp,sp,32
    80005dc8:	8082                	ret

0000000080005dca <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80005dca:	1101                	addi	sp,sp,-32
    80005dcc:	ec06                	sd	ra,24(sp)
    80005dce:	e822                	sd	s0,16(sp)
    80005dd0:	e426                	sd	s1,8(sp)
    80005dd2:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80005dd4:	100024f3          	csrr	s1,sstatus
    80005dd8:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80005ddc:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80005dde:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80005de2:	88efb0ef          	jal	80000e70 <mycpu>
    80005de6:	5d3c                	lw	a5,120(a0)
    80005de8:	cb99                	beqz	a5,80005dfe <push_off+0x34>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80005dea:	886fb0ef          	jal	80000e70 <mycpu>
    80005dee:	5d3c                	lw	a5,120(a0)
    80005df0:	2785                	addiw	a5,a5,1
    80005df2:	dd3c                	sw	a5,120(a0)
}
    80005df4:	60e2                	ld	ra,24(sp)
    80005df6:	6442                	ld	s0,16(sp)
    80005df8:	64a2                	ld	s1,8(sp)
    80005dfa:	6105                	addi	sp,sp,32
    80005dfc:	8082                	ret
    mycpu()->intena = old;
    80005dfe:	872fb0ef          	jal	80000e70 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80005e02:	8085                	srli	s1,s1,0x1
    80005e04:	8885                	andi	s1,s1,1
    80005e06:	dd64                	sw	s1,124(a0)
    80005e08:	b7cd                	j	80005dea <push_off+0x20>

0000000080005e0a <acquire>:
{
    80005e0a:	1101                	addi	sp,sp,-32
    80005e0c:	ec06                	sd	ra,24(sp)
    80005e0e:	e822                	sd	s0,16(sp)
    80005e10:	e426                	sd	s1,8(sp)
    80005e12:	1000                	addi	s0,sp,32
    80005e14:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80005e16:	fb5ff0ef          	jal	80005dca <push_off>
  if(holding(lk))
    80005e1a:	8526                	mv	a0,s1
    80005e1c:	f85ff0ef          	jal	80005da0 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80005e20:	4705                	li	a4,1
  if(holding(lk))
    80005e22:	e105                	bnez	a0,80005e42 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80005e24:	87ba                	mv	a5,a4
    80005e26:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80005e2a:	2781                	sext.w	a5,a5
    80005e2c:	ffe5                	bnez	a5,80005e24 <acquire+0x1a>
  __sync_synchronize();
    80005e2e:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80005e32:	83efb0ef          	jal	80000e70 <mycpu>
    80005e36:	e888                	sd	a0,16(s1)
}
    80005e38:	60e2                	ld	ra,24(sp)
    80005e3a:	6442                	ld	s0,16(sp)
    80005e3c:	64a2                	ld	s1,8(sp)
    80005e3e:	6105                	addi	sp,sp,32
    80005e40:	8082                	ret
    panic("acquire");
    80005e42:	00002517          	auipc	a0,0x2
    80005e46:	89e50513          	addi	a0,a0,-1890 # 800076e0 <etext+0x6e0>
    80005e4a:	d05ff0ef          	jal	80005b4e <panic>

0000000080005e4e <pop_off>:

void
pop_off(void)
{
    80005e4e:	1141                	addi	sp,sp,-16
    80005e50:	e406                	sd	ra,8(sp)
    80005e52:	e022                	sd	s0,0(sp)
    80005e54:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80005e56:	81afb0ef          	jal	80000e70 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80005e5a:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80005e5e:	8b89                	andi	a5,a5,2
  if(intr_get())
    80005e60:	e78d                	bnez	a5,80005e8a <pop_off+0x3c>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80005e62:	5d3c                	lw	a5,120(a0)
    80005e64:	02f05963          	blez	a5,80005e96 <pop_off+0x48>
    panic("pop_off");
  c->noff -= 1;
    80005e68:	37fd                	addiw	a5,a5,-1
    80005e6a:	0007871b          	sext.w	a4,a5
    80005e6e:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80005e70:	eb09                	bnez	a4,80005e82 <pop_off+0x34>
    80005e72:	5d7c                	lw	a5,124(a0)
    80005e74:	c799                	beqz	a5,80005e82 <pop_off+0x34>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80005e76:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80005e7a:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80005e7e:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80005e82:	60a2                	ld	ra,8(sp)
    80005e84:	6402                	ld	s0,0(sp)
    80005e86:	0141                	addi	sp,sp,16
    80005e88:	8082                	ret
    panic("pop_off - interruptible");
    80005e8a:	00002517          	auipc	a0,0x2
    80005e8e:	85e50513          	addi	a0,a0,-1954 # 800076e8 <etext+0x6e8>
    80005e92:	cbdff0ef          	jal	80005b4e <panic>
    panic("pop_off");
    80005e96:	00002517          	auipc	a0,0x2
    80005e9a:	86a50513          	addi	a0,a0,-1942 # 80007700 <etext+0x700>
    80005e9e:	cb1ff0ef          	jal	80005b4e <panic>

0000000080005ea2 <release>:
{
    80005ea2:	1101                	addi	sp,sp,-32
    80005ea4:	ec06                	sd	ra,24(sp)
    80005ea6:	e822                	sd	s0,16(sp)
    80005ea8:	e426                	sd	s1,8(sp)
    80005eaa:	1000                	addi	s0,sp,32
    80005eac:	84aa                	mv	s1,a0
  if(!holding(lk))
    80005eae:	ef3ff0ef          	jal	80005da0 <holding>
    80005eb2:	c105                	beqz	a0,80005ed2 <release+0x30>
  lk->cpu = 0;
    80005eb4:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80005eb8:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80005ebc:	0310000f          	fence	rw,w
    80005ec0:	0004a023          	sw	zero,0(s1)
  pop_off();
    80005ec4:	f8bff0ef          	jal	80005e4e <pop_off>
}
    80005ec8:	60e2                	ld	ra,24(sp)
    80005eca:	6442                	ld	s0,16(sp)
    80005ecc:	64a2                	ld	s1,8(sp)
    80005ece:	6105                	addi	sp,sp,32
    80005ed0:	8082                	ret
    panic("release");
    80005ed2:	00002517          	auipc	a0,0x2
    80005ed6:	83650513          	addi	a0,a0,-1994 # 80007708 <etext+0x708>
    80005eda:	c75ff0ef          	jal	80005b4e <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
