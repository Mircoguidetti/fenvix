#include <linux/perf_event.h>
#include <sys/syscall.h>
#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
int main(){struct perf_event_attr a;memset(&a,0,sizeof a);a.type=PERF_TYPE_HARDWARE;a.size=sizeof a;a.config=PERF_COUNT_HW_INSTRUCTIONS;a.disabled=1;a.exclude_kernel=1;a.exclude_hv=1;
int fd=syscall(__NR_perf_event_open,&a,0,-1,-1,0);if(fd<0){perror("perf_event_open");return 1;}
ioctl(fd,PERF_EVENT_IOC_RESET,0);ioctl(fd,PERF_EVENT_IOC_ENABLE,0);volatile long s=0;for(long i=0;i<1000000;i++)s+=i;ioctl(fd,PERF_EVENT_IOC_DISABLE,0);long long c;read(fd,&c,8);printf("istruzioni %lld\n",c);}
