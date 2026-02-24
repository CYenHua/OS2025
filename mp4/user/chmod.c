#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fs.h"
#include "kernel/fcntl.h"
#include "kernel/param.h"





int recursion(char *path, int set, int bits, int recursive) {
    //printf("recursion: %s\n", path);
    int fd = open(path, O_LS);
    if(fd < 0) {
        //printf("debug25\n");
        fprintf(2, "chmod: cannot chmod %s\n", path);
        return 0;
    }

    struct stat st;
    if (fstat(fd, &st) < 0) {
        fprintf(2, "chmod: cannot stat %s\n", path);
        close(fd);
        return 0;
    }
    //printf("debug26\n");
    if(set == 0 && bits & M_READ){
        if(st.type == T_SYMLINK && recursive){
            
            close(fd);
            fd = open(path, O_LS);
            if (fd < 0) {
                fprintf(2, "chmod: cannot chmod %s\n", path);
                return 0;
            }
            if (fstat(fd, &st) < 0) {
                fprintf(2, "chmod: cannot stat %s\n", path);
                close(fd);
                return 0;
            }
        }
        if(st.type == T_DIR && recursive){
            close(fd);
            fd = open(path, O_RDONLY);
            if (fd < 0) {
                fprintf(2, "chmod: cannot chmod %s\n", path);
                return 0;
            }
            struct dirent de;
            char buf[512];
            strcpy(buf, path);
            char *p = buf + strlen(buf);
            *p++ = '/';
            *p = 0;
            while (read(fd, &de, sizeof(de)) == sizeof(de)) {
                if (de.inum == 0 || !strcmp(de.name, ".") || !strcmp(de.name, ".."))
                    continue;

                memmove(p, de.name, DIRSIZ);
                p[DIRSIZ] = 0;
                
                if(!recursion(buf, set, bits, recursive)){
                    close(fd);
                    return 0;
                }
            }
        }
        if(!chmod(path, (set << 8) | bits)){
            fprintf(2, "chmod: cannot chmod %s\n", path);
            close(fd);
            return 0;


        }
        close(fd);
        return 1;
        
    }
    else{
        //printf("chmod: set=%d bits=%d\n", set, bits);
        if(!chmod(path, (set << 8) | bits)){
            fprintf(2, "chmod: cannot chmod %s\n", path);
            close(fd);
            return 0;
        }
        if(st.type == T_DIR && recursive){
            close(fd);
            fd = open(path, O_RDONLY);
            if (fd < 0) {
                fprintf(2, "chmod: cannot chmod %s\n", path);
                return 0;
            }
            struct dirent de;
            char buf[512];
            strcpy(buf, path);
            char *p = buf + strlen(buf);
            *p++ = '/';
            *p = 0;
            while (read(fd, &de, sizeof(de)) == sizeof(de)) {
                if (de.inum == 0 || !strcmp(de.name, ".") || !strcmp(de.name, ".."))
                    continue;

                memmove(p, de.name, DIRSIZ);
                p[DIRSIZ] = 0;
                
                if(!recursion(buf, set, bits, recursive)){
                    //fprintf(2, "chmod: cannot chmod %s\n", path);
                    close(fd);
                    return 0;
                }
            }

        }
        close(fd);
        return 1;
        
    }
}

int main(int argc, char *argv[])
{
    int recursive = 0;
    int argi = 1;

    if (argc < 3) {
        fprintf(2, "Usage: chmod [-R] (+|-)(r|w|rw|wr) file_name|dir_name\n");
        exit(1);
    }

    if (!strcmp(argv[1], "-R")) {
        recursive = 1;
        argi++;
    }

    int set = (argv[argi][0] == '+') ? 1 : (argv[argi][0] == '-' ? 0 : -1);
    if (set == -1){
        fprintf(2, "Usage: chmod [-R] (+|-)(r|w|rw|wr) file_name|dir_name\n");
        exit(1);
    }
    
    int bits = 0;
    for (int i = 1; i < strlen(argv[argi]); i++) {
        if (argv[argi][i] == 'r') bits |= M_READ;
        else if (argv[argi][i] == 'w') bits |= M_WRITE;
        else{
            fprintf(2, "Usage: chmod [-R] (+|-)(r|w|rw|wr) file_name|dir_name\n");
            exit(1);
        }       
    }
    argi++;

    recursion(argv[argi], set, bits, recursive);
    
    
   

    

    
    exit(0);
}
