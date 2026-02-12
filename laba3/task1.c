#include <stdio.h>
#include <math.h>

#define N 8 
double corr(int *x,int *y){
    double sum=0;
    for(int i=0;i<N;i++){
        sum+=x[i]*y[i];
    }
    return sum;
};
double normal_corr(int *x,int *y){
    double num = 0; 
    double sx = 0;   
    double sy = 0;    

    for (int i = 0; i < N; i++)
    {
        num+=x[i]*y[i];
        sx+=x[i]*x[i];
        sy+=y[i]*y[i];
    }
    double coren=sqrt(sx*sy);
    if(coren==0) return 0;
    return num/coren;
};

int main(){
    int a[N] = {6, 2, 3, -2, -4, -4, 1, 1};
    int b[N] = {3, 1, 5, 0, -3, -4, 2, 3};
    int c[N] = {-1, -1, 3, -9, 2, -8, 4, -4};

    double ab=corr(a,b);
    double ac=corr(a,c);
    double bc=corr(b,c);

    double ab_n=normal_corr(a,b);
    double ac_n=normal_corr(a,c);
    double bc_n=normal_corr(b,c);

    printf("Корреляция\n");
    printf("   a   b   c\n");
    printf("a  -  %3.f %3.f\n", ab, ac);
    printf("b %3.f  -  %3.f\n", ab, bc);
    printf("c %3.f %3.f  -\n\n", ac, bc);

    printf("Нормализованная корреляция\n");
    printf("    a     b     c\n");
    printf("a   -    %.3f  %.3f\n", ab_n, ac_n);
    printf("b  %.3f  -     %.3f\n", ab_n, bc_n);
    printf("c  %.3f  %.3f   -\n", ac_n, bc_n);

    return 0;
}