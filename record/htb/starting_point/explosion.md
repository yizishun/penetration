# explosion

## 信息收集

首先nmap扫端口

```sh
$ sudo nmap -sS -sV 10.129.1.13
Starting Nmap 7.96 ( https://nmap.org ) at 2025-08-26 23:31 CST
Nmap scan report for 10.129.1.13
Host is up (0.45s latency).
Not shown: 995 closed tcp ports (reset)
PORT     STATE SERVICE       VERSION
135/tcp  open  msrpc         Microsoft Windows RPC
139/tcp  open  netbios-ssn   Microsoft Windows netbios-ssn
445/tcp  open  microsoft-ds?
3389/tcp open  ms-wbt-server Microsoft Terminal Services
5985/tcp open  http          Microsoft HTTPAPI httpd 2.0 (SSDP/UPnP)
Service Info: OS: Windows; CPE: cpe:/o:microsoft:windows

Service detection performed. Please report any incorrect results at https://nmap.org/submit/ .
Nmap done: 1 IP address (1 host up) scanned in 34.12 seconds
```

3389是我熟悉的远程桌面，但是前几个有点不太熟悉，打算大致看一下

### 135 msrpc

#### 简介

rpc全称Remote Procedure Call，是一个代码远程执行的东西，概念感觉很像api

有个视频感觉介绍的很不错 [what is rpc](https://www.youtube.com/watch?v=MdaGuP6-bKs&pp=ygUII3JwYzEyMzQ%3D)，意思就是，像服务器去请求一个func，就像请求一个资源一样

#### 交互

之后就是如何去和msrpc进行交互，基本上我认为就是发http请求，请求需要的函数

```sh
# nc
$ nc -vz 10.129.1.13 135

# nmap 
$ sudo nmap -p 135 -sV '--script=msrpc-enum' 10.129.1.13
PORT    STATE SERVICE VERSION
135/tcp open  msrpc   Microsoft Windows RPC
Service Info: OS: Windows; CPE: cpe:/o:microsoft:windows

# rpcclient — tool for executing client side MS-RPC functions
$ rpcclient -N 10.129.1.13
Can't load /opt/homebrew/etc/smb.conf - run testparm to debug it
Bad SMB2 (sign_algo_id=1) signature for message
[0000] 00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   ........ ........
[0000] E0 60 3D 30 21 A4 7B E9   0C 68 07 E2 37 98 C2 33   �=0!{�.h.�.�
Cannot connect to server.  Error was NT_STATUS_ACCESS_DENIED
$ rpcclient -U "" -N 10.129.1.13
Can't load /opt/homebrew/etc/smb.conf - run testparm to debug it
Cannot connect to server.  Error was NT_STATUS_ACCESS_DENIED

# rpcinfo
$ rpcinfo -T tcp -p 10.129.1.13:135
rpcinfo: can't contact portmapper: rpcinfo: RPC: Unable to receive; errno = Connection reset by peer
```

到这里有点感觉像是有诸如防火墙的东西挡住了，或者说是没有权限访问

感觉有点暂时stuck了，选择使用其他的端口

### 139 netbios-ssn

在搜索相关信息的时候，发现一个 [blog][https://zwoosh.medium.com/nmap-vs-windows-netbios-ssn-msrpc-microsoft-ds-and-ms-wbt-server-a3fd3781fe74] ，这个blog讲解了windows上面的 135，139，445，3389这几个端口为什么总是同时开放

#### 简介

这个好像是一个巨老无比的东西，比TCP/IP主导之前就出现的东西，然后NetBios在当今运行在tcp/ip上，为一些老的应用程序提供API

然后UDP 137端口通常是netbios-ns，即name service，在netbios中，每台计算机有一个name，即ns提供name解析服务，类似DNS

而netbios-ssn是Session Service

> *“This is perhaps the most known Windows port of all, as it is used to transfer files over TCP. This is both the port that NULL Sessions are established over and the port that file and printer sharing takes place on.” —* [*Windows File Sharing: Facing the Mystery*](https://danielmiessler.com/blog/windowsfilesharing)

啊感觉上面的那个博客讲的真好，我贴几张图片

<img src="/Users/yizishun/Library/Application Support/typora-user-images/image-20250827112936359.png" alt="image-20250827112936359" style="zoom:50%;" />

<img src="/Users/yizishun/Library/Application Support/typora-user-images/image-20250827112955025.png" alt="image-20250827112955025" style="zoom:50%;" />

### 445 microsoft-ds

#### 简介

这个就是上述说的SMB服务，一般来说，有他就不需要走139 netbios-ssn了

然后，rpc会通过多种方式来进行传输，有一张图

<img src="/Users/yizishun/Library/Application Support/typora-user-images/image-20250827120355799.png" alt="image-20250827120355799" style="zoom:50%;" />



### 3389 ms-wbt-server

啊这个service比较熟悉，是windows的远程桌面

#### 交互

使用mac的windows app进行连接

<img src="/Users/yizishun/Library/Application Support/typora-user-images/image-20250827130625875.png" alt="image-20250827130625875" style="zoom:40%;" />

发现需要用户名和密码，但是其实到这里已经说明对方确实开启了远程桌面

然后思考一下，现在的思路貌似也只有尝试默认密码和用户名了

尝试Administrator以及空密码，成功登入（

<img src="/Users/yizishun/Library/Application Support/typora-user-images/image-20250827140505913.png" alt="image-20250827140505913" style="zoom:50%;" />
