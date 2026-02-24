#include "kernel/types.h"
#include "kernel/stat.h"
#include "user/user.h"
#include "kernel/fs.h"
#include "kernel/fcntl.h"



typedef struct num{
    int dir_num;
    int file_num;
}Num;

char key;
Num totalnum;


int count_key(char *path){
    int len = strlen(path);
    int cnt = 0;
    for(int i = 0; i < len; i++){
        if(path[i] == key)  cnt++;
    }
    return cnt;
}

void triverse(char *path){
    struct stat state;
    struct dirent dir;
    int fd = open(path, O_RDONLY);
    fstat(fd, &state);
    if(state.type == T_FILE){
        totalnum.file_num++;
        printf("%s %d\n", path, count_key(path));
        close(fd);
        return;
    }
    else{
        printf("%s %d\n", path, count_key(path));
        totalnum.dir_num++;
        /*char *ptr = &path[strlen(path)];
        *ptr = '/';
        ptr++;
        *ptr = '\0';*/
        int pathlen = strlen(path);
        path[pathlen] = '/';
        path[pathlen + 1] = '\0';
        while (read(fd, &dir, sizeof(dir)) == sizeof(dir)){
            if(dir.inum == 0 || strcmp(dir.name, ".") == 0 || strcmp(dir.name, "..") == 0) continue;
            //strcpy(ptr, dir.name);
            strcpy(path + pathlen + 1, dir.name);
            triverse(path);
            path[pathlen + 1] = '\0';
        } 
    }
    close(fd);
    return;
}

int valid(char *root_path){
    int root_fd = open(root_path, O_RDONLY);
    if(root_fd < 0){
        printf("%s [error opening dir]\n", root_path);
        close(root_fd);
        return -1;
    }
    struct stat state;
    fstat(root_fd, &state);
    if(state.type != T_DIR){
        printf("%s [error opening dir]\n", root_path);
        close(root_fd);
        return -1;
    }
    close(root_fd);
    return 1;
}
int main(int argc, char *argv[]){
    key = argv[2][0];
    char root_path[70] = {};
    int len = strlen(argv[1]);
    memcpy(root_path, argv[1], strlen(argv[1]));
    root_path[len] = '\0';
    int fd[2];
    pipe(fd);
    int pid = fork();
    if(pid == 0){ //child
        close(fd[0]);
        if(valid(root_path) == 1){
            triverse(root_path);
            totalnum.dir_num--; //root directory
        }

        write(fd[1], &totalnum, sizeof(Num));
        close(fd[1]);
        exit(0);
    }
    else{ //parent
        close(fd[1]);
        Num result;
        read(fd[0], &result, sizeof(Num));
        printf("\n%d directories, %d files\n", result.dir_num, result.file_num);
        close(fd[0]);
        wait(0);
    }
    exit(0);
}