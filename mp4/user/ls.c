#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fs.h"
#include "kernel/fcntl.h"
#include "kernel/param.h"

char *fmtname(char *path)
{
    static char buf[DIRSIZ + 1];
    char *p;

    // Find first character after last slash.
    for (p = path + strlen(path); p >= path && *p != '/'; p--)
        ;
    p++;

    // Return blank-padded name.
    if (strlen(p) >= DIRSIZ)
        return p;
    memmove(buf, p, strlen(p));
    memset(buf + strlen(p), ' ', DIRSIZ - strlen(p));
    return buf;
}
/* TODO: Access Control & Symbolic Link */
void ls(char *path)
{
    char buf[512], *p;
    int fd;
    struct dirent de;
    struct stat st;
    int sym_fd;
    if ((fd = open(path, O_NOACCESS)) < 0)
    {
        fprintf(2, "ls: cannot open %s\n", path);
        return;
    }

    if (fstat(fd, &st) < 0)
    {
        fprintf(2, "ls: cannot stat %s\n", path);
        close(fd);
        return;
    }
    char mode[5] = {};
    if(st.mode == M_READ)
        strcpy(mode, "r-");
    else if (st.mode == M_WRITE)
        strcpy(mode, "-w");
    else if (st.mode == M_ALL)
        strcpy(mode, "rw");
    else 
        strcpy(mode, "--");
    switch (st.type)
    {
    case T_FILE:
        printf("%s %d %d %l %s\n", fmtname(path), st.type, st.ino, st.size, mode);
        break;
    case T_SYMLINK:
        
        sym_fd = open(path, O_LS);
        if(sym_fd < 0){
            printf("ls: cannot open %s\n", path);
            return;
        }
        struct stat sym_st;
        if (fstat(sym_fd, &sym_st) < 0){
            fprintf(2, "ls: cannot stat %s\n", path);
            close(sym_fd);
            return;
        }
        if(sym_st.type == T_FILE){


            printf("%s %d %d %l %s\n", fmtname(path), st.type, st.ino, st.size, mode);
            close(sym_fd);
        }
        else if(sym_st.type == T_DIR){
            //printf("sym_st=dir\n");
            int dir_fd = open(path, O_RDONLY);
            //printf("sym_st=dir\n");
            if(dir_fd < 0){
                printf("ls: cannot open %s\n", path);
                return;
            }
            if (strlen(path) + 1 + DIRSIZ + 1 > sizeof buf){
                printf("ls: path too long\n");
                break;
            }
            strcpy(buf, path);
            p = buf + strlen(buf);
            *p++ = '/';
            while (read(dir_fd, &de, sizeof(de)) == sizeof(de))
            {
                if (de.inum == 0)
                    continue;
                memmove(p, de.name, DIRSIZ);
                p[DIRSIZ] = 0;
                int child_fd = open(buf, O_NOACCESS);
                if (child_fd < 0){
                    printf("ls: cannot open %s\n", buf);
                    continue;
                }
                if (fstat(child_fd, &st) < 0){
                    printf("ls: cannot stat %s\n", buf);
                    close(child_fd);
                    continue;
                }

                close(child_fd);
                if(st.mode == M_READ)
                    strcpy(mode, "r-");
                else if (st.mode == M_WRITE)
                    strcpy(mode, "-w");
                else if (st.mode == M_ALL)
                    strcpy(mode, "rw");
                else 
                    strcpy(mode, "--");
                printf("%s %d %d %d %s\n", fmtname(buf), st.type, st.ino, st.size, mode);

            }
            close(sym_fd);
        }
        close(fd);
        
        

        
        break;
    case T_DIR:
        close(fd);
        fd = open(path, O_RDONLY);
        if(fd < 0)
        {
            printf("ls: cannot open %s\n", path);
            return;
        }
        if (strlen(path) + 1 + DIRSIZ + 1 > sizeof buf)
        {
            printf("ls: path too long\n");
            break;
        }
        strcpy(buf, path);
        p = buf + strlen(buf);
        *p++ = '/';
        while (read(fd, &de, sizeof(de)) == sizeof(de))
        {
            if (de.inum == 0)
                continue;
            memmove(p, de.name, DIRSIZ);
            p[DIRSIZ] = 0;
            int child_fd = open(buf, O_NOACCESS);
            if (child_fd < 0){
                printf("ls: cannot open %s\n", buf);
                continue;
            }
            if (fstat(child_fd, &st) < 0){
                printf("ls: cannot stat %s\n", buf);
                close(child_fd);
                continue;
            }

            close(child_fd);
            if(st.mode == M_READ)
                strcpy(mode, "r-");
            else if (st.mode == M_WRITE)
                strcpy(mode, "-w");
            else if (st.mode == M_ALL)
                strcpy(mode, "rw");
            else 
                strcpy(mode, "--");
            printf("%s %d %d %d %s\n", fmtname(buf), st.type, st.ino, st.size, mode);

        }
        break;
    }

    close(fd);
}

int main(int argc, char *argv[])
{
    int i;

    if (argc < 2)
    {
        ls(".");
        exit(0);
    }
    for (i = 1; i < argc; i++)
        ls(argv[i]);
    exit(0);
}
