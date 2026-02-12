#include <stdio.h>
#include <math.h>
#include <stdlib.h>
#include <time.h>
#define M 8
#define SEQ_LEN 255  // 2^M-1
void shift_register(int reg[M], int feedback)
{
    int i;
    for (i=M-1;i>0;i--) {
        reg[i]=reg[i-1];
    }
    reg[0]=feedback;
}
void m_sequence(int init[M],int output[SEQ_LEN])
{
    int reg[M];
    int i, k;
    for (i =0;i<M;i++)
        reg[i]=init[i];

    for (k=0;k<SEQ_LEN;k++) {
        output[k]=reg[4];   
        int feedback=reg[4]^reg[2];
        shift_register(reg, feedback);
    }
}
void gold_sequence(int a[SEQ_LEN], int b[SEQ_LEN], int out[SEQ_LEN])
{
    int i;
    for (i=0;i<SEQ_LEN;i++) {
        out[i]=a[i]^b[i];
    }
}
double autocorr_shift(int seq[SEQ_LEN], int shift)
{
    int sovpalo=0;
    int otlichie=0;
    for (int i=0;i<SEQ_LEN;i++) {
        int j = (i-shift+SEQ_LEN)%SEQ_LEN;
        if (seq[i]==seq[j])
            sovpalo++;
        else
            otlichie++;
    }
    int one = 0;
    for (int i = 0; i < SEQ_LEN; i++)
        if (seq[i] == 1) one++;

    int zero = SEQ_LEN - one;
    return (double)(sovpalo-otlichie)/SEQ_LEN;
}
double crosscorr(int seq1[SEQ_LEN], int seq2[SEQ_LEN], int shift)
{
    int sovpalo=0;
    int otlichie=0;

    for (int i=0;i<SEQ_LEN;i++) {
        int j=(i-shift+SEQ_LEN)%SEQ_LEN;
        if (seq1[i]==seq2[j])
            sovpalo++;
        else
            otlichie++;
    }

    return (double)(sovpalo-otlichie) / SEQ_LEN;
}
void check_seq_prop(int seq[SEQ_LEN]) {
    int N = SEQ_LEN;
    int check_props = 0;
    int ones = 0, zeros = 0;
    for (int i = 0; i < N; i++) {
        if (seq[i] == 1) ones++;
        else zeros++;
    }

    if (abs(zeros - ones) <= 1) {
        printf(" 1) Баланс 0 и 1: OK\n");
        check_props++;
    } else {
        printf(" 1) Баланс 0 и 1: FAIL\n");
    }

    int cycles_zero[N];
    int cycles_one[N];
    for (int i = 0; i < N; i++) {
        cycles_zero[i] = 0;
        cycles_one[i] = 0;
    }

    int current_run = 1;

    for (int i = 1; i <= N; i++) {
        if (i < N && seq[i] == seq[i - 1]) {
            current_run++;
        } else {
            if (seq[i - 1] == 1) cycles_one[current_run]++;
            else cycles_zero[current_run]++;
            current_run = 1;
        }
    }

    printf("\nЦиклы:\n");
    for (int i = 1; i < N; i++) {
        if (cycles_one[i] != 0 || cycles_zero[i] != 0) {
            printf("  Длина %d:   1 -> %d,   0 -> %d\n", i, cycles_one[i], cycles_zero[i]);
        }
    }
    int cycle_ok = 1;
    for (int i = 1; i < N; i++) {
    if (cycles_one[i] > 0 || cycles_zero[i] > 0) {
        if (abs(cycles_one[i] - cycles_zero[i]) > 3) { 
            cycle_ok = 0; 
            break;
        }
    }
}

    if (cycle_ok) {
        printf("\n2) Свойство цикличности OK\n");
        check_props++;
    } else {
        printf("\n2) Свойство цикличности FAIL\n");
    }
    printf("\nАвтокорреляции:\n");
    double Rvals[N];
    for (int s = 1; s < N; s++) {
        Rvals[s] = autocorr_shift(seq, s);
        printf("%.4f ", Rvals[s]);
    }
    printf("\n");
    double ideal = -1.0 / N;
int ok = 1;

for (int s = 1; s < N; s++) {
    if (fabs(Rvals[s] - ideal) > 0.01) { 
        ok = 0;
        break;
    }
}

if (ok) {
    printf("3) Автокорреляция  OK\n");
    check_props++;
} else {
    printf("3) Автокорреляция FAIL\n");
}
    if (check_props == 3) {
        printf("Последовательность является псевдослучайной длина %d\n",SEQ_LEN);
    } else {
        printf("Последовательность НЕ псевдослучайная(%d/3 свойств длина %d)\n", check_props,SEQ_LEN);
    }
}
int taps[][5] = {
    {0},              
    {0},                 
    {2,1,0},            
    {3,2,0},         
    {4,1,0},         
    {5,2,0},        
    {6,1,0},            
    {7,3,0},             
    {8,6,5,4,0}          
};

void mseq_primitive(int m, int output[])
{
    int L = (1 << m) - 1;
    int reg[8];

    reg[0] = 1;
    for (int i = 1; i < m; i++)
        reg[i] = rand() % 2;

    for (int k = 0; k < L; k++)
    {
        output[k] = reg[m - 1]; 
        int fb = 0;
        for (int i = 0; taps[m][i] != 0; i++)
        {
            int tap = taps[m][i] - 1;
            fb ^= reg[tap];
        }
        for (int i = m - 1; i > 0; i--)
            reg[i] = reg[i - 1];

        reg[0] = fb;
    }
}

void gold_primitive(int m, int gold[], int *len)
{
    if (m < 2) m = 2;
    if (m > 8) m = 8;

    int L = (1 << m) - 1;
    *len = L;

    int seq1[255];
    int seq2[255];

    mseq_primitive(m, seq1);
    mseq_primitive(m, seq2);

    for (int i = 0; i < L; i++)
        gold[i] = seq1[i] ^ seq2[i];
}

int main()
{
    srand(time(NULL));
    // int x[] = {0,1,0,1,0}; //10
    // int y[] = {1,0,0,0,1}; //10+7


    int m=8;
    int gold_seq[255];
    int gold_len;
    int reg[255];

    for (int i = 1; i < 255; i++)
        reg[i] = rand() % 2;

    gold_primitive(m, gold_seq, &gold_len);
    printf("Gold(%d): длина = %d бит\n", m, gold_len);
    for (int i = 0; i < gold_len; i++)
        printf("%d", gold_seq[i]);
    printf("\n");
    // int a[M]={0,1,0,1,1}; //x=10+1 =11 
    // int b[M]={0,1,1,0,0}; // y=17-5 =12
    // int mseq_x[SEQ_LEN];
    // int mseq_y[SEQ_LEN];
    // int mseq_a[SEQ_LEN];
    // int mseq_b[SEQ_LEN];
    //int gold[SEQ_LEN];
    // int gold_new[SEQ_LEN];
    // m_sequence(x, mseq_x);
    // m_sequence(y, mseq_y);
    // m_sequence(a, mseq_a);
    // m_sequence(b, mseq_b);
    //gold_sequence(mseq_x, mseq_y, gold);
    // gold_sequence(mseq_a, mseq_b, gold_new);
    // printf("1)последовательность голда %d бит\n", SEQ_LEN);
    // for (int i = 0; i < SEQ_LEN; i++) {
    //     printf("%d", gold[i]);
    // }
    // printf("\n");
    // printf("3)последовательность голда %d бит\n", SEQ_LEN);
    // for (int i = 0; i < SEQ_LEN; i++) {
    //     printf("%d", gold_new[i]);
    // }
    // printf("\n");
    
    // double R_cross = crosscorr(gold, gold_new, 0);
    // printf("\n4) Взаимная корреляция gold и gold_new при сдвиге 0: % .5f\n", R_cross);
    // printf("\nВзаимная корреляция gold и gold_new для каждого сдвига:\n");
    // printf("Сдвиг  R_cross\n");
    // for (int s = 0; s <= SEQ_LEN; s++) {
    //     double R_cross = crosscorr(gold, gold_new, s % SEQ_LEN);
    //     if(R_cross==1)
    //     printf("%2d    % .5f\n", s, R_cross);
    // }
    // printf("\n");
    printf("Сдвиг  биты                  Значение R\n");
    for (int s = 0; s < gold_len; s++) {
        printf("%2d    ", s);
        for (int b = 0; b < gold_len; b++) {
            int idx = (b-s+gold_len) % gold_len;
            printf("%d", gold_seq[idx]);
        }
        double autocorr = autocorr_shift(gold_seq, s);
        printf("  % .5f\n", autocorr);
    }

    check_seq_prop(gold_seq);
    for (int i = 1; i < 255; i++)
        printf("%d",reg[i]);
        
    check_seq_prop(reg);
    return 0;
}


