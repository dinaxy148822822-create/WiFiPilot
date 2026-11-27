#ifndef WP_IPC_H
#define WP_IPC_H
#import <Foundation/Foundation.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/time.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <errno.h>
#include <string.h>
#define WP_SOCKET "/var/run/local.wifipilot.sock"
#define WP_MAX_MESSAGE 65536u
static inline BOOL WPTransfer(int fd,void *buffer,size_t count,BOOL sending) {
    char *bytes=buffer;while(count){ssize_t n=sending?send(fd,bytes,count,0):recv(fd,bytes,count,0);if(n<0&&errno==EINTR)continue;if(n<=0)return NO;bytes+=n;count-=(size_t)n;}return YES;
}
static inline void WPTimeouts(int fd) {struct timeval tv={2,0};setsockopt(fd,SOL_SOCKET,SO_RCVTIMEO,&tv,sizeof(tv));setsockopt(fd,SOL_SOCKET,SO_SNDTIMEO,&tv,sizeof(tv));int one=1;setsockopt(fd,SOL_SOCKET,SO_NOSIGPIPE,&one,sizeof(one));}
static inline NSDictionary *WPRead(int fd) {
    uint32_t wire=0;if(!WPTransfer(fd,&wire,4,NO))return nil;uint32_t count=ntohl(wire);if(!count||count>WP_MAX_MESSAGE)return nil;
    NSMutableData *data=[NSMutableData dataWithLength:count];if(!WPTransfer(fd,data.mutableBytes,count,NO))return nil;
    id value=[NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];return [value isKindOfClass:NSDictionary.class]?value:nil;
}
static inline BOOL WPWrite(int fd,NSDictionary *value) {
    NSData *data=[NSJSONSerialization dataWithJSONObject:value options:0 error:NULL];if(!data.length||data.length>WP_MAX_MESSAGE)return NO;uint32_t wire=htonl((uint32_t)data.length);
    return WPTransfer(fd,&wire,4,YES)&&WPTransfer(fd,(void *)data.bytes,data.length,YES);
}
static inline NSDictionary *WPRequest(NSDictionary *request) {
    int fd=socket(AF_UNIX,SOCK_STREAM,0);if(fd<0)return nil;WPTimeouts(fd);struct sockaddr_un addr;memset(&addr,0,sizeof(addr));addr.sun_family=AF_UNIX;strlcpy(addr.sun_path,WP_SOCKET,sizeof(addr.sun_path));
    if(connect(fd,(struct sockaddr *)&addr,sizeof(addr))<0){close(fd);return nil;}
    NSDictionary *response=WPWrite(fd,request)?WPRead(fd):nil;close(fd);return response;
}
#endif
