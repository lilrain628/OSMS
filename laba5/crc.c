#include <stdio.h>
#include <time.h>
#include <stdlib.h>

#define LEN 7  // G-1 нулей
int G[8] = {1,1,0,1,1,1,1,0}; // полином
void xor_bit(int *a, int *b) {
    for(int i = 0; i < 8; i++)
        a[i] ^= b[i];
}

void CRC(int N, int data[], int crc[]) {
    int temp[N + LEN];
    for(int i = 0; i < N; i++)
        temp[i] = data[i];
    for(int i = N; i < N + LEN; i++)
        temp[i] = 0;
    for(int i = 0; i < N; i++)
        if(temp[i] == 1)
            xor_bit(&temp[i], G);
    for(int i = 0; i < LEN; i++)
        crc[i] = temp[N + i];
}
int errors(int N, int data_crc[], int ostatok[]) {
    int temp[N+LEN];
    for(int i=0;i<N+LEN;i++)
        temp[i] = data_crc[i];

    for(int i=0;i<N;i++)
        if(temp[i]==1)
            xor_bit(&temp[i], G);

    for(int i=0; i<LEN;i++)
        ostatok[i] = temp[N+i];

    for(int i=0;i<LEN; i++)
        if(ostatok[i] !=0)
            return 1; 
    return 0; 
}
int main() {
    srand(time(NULL));
    int number = 10;
    int N1 = 20 + number;
    int data1[N1], crc1[LEN], data_crc1[N1 + LEN], ost1[LEN];

    printf("Данные для %d бит: ", N1);
    for(int i = 0; i < N1; i++) {
        data1[i] = rand() & 1;
        printf("%d", data1[i]);
    }
    printf("\n");

    CRC(N1, data1, crc1);

    for(int i = 0; i < N1; i++) data_crc1[i] = data1[i];
    for(int i = 0; i < LEN; i++) data_crc1[N1 + i] = crc1[i];

    printf("CRC= ");
    for(int i = 0; i < LEN; i++) printf("%d", crc1[i]);
    printf("\n");

    printf("Данные+CRC: ");
    for(int i = 0; i < N1 + LEN; i++) printf("%d", data_crc1[i]);
    printf("\n");

    if(errors(N1, data_crc1, ost1))
        printf("oшибка ");
    else
        printf("oшибок нет ");

    printf("Остаток: ");
    for(int i = 0; i < LEN; i++) printf("%d", ost1[i]);
    printf("\n\n");

    int N2 = 250;
    int data2[N2], crc2[LEN], data_crc2[N2 + LEN], ost2[LEN];

    printf("Данные для %d бит: ", N2);
    for(int i = 0; i < N2; i++) {
        data2[i] = rand() & 1;
        printf("%d", data2[i]);
    }
    printf("\n");

    CRC(N2, data2, crc2);

    for(int i = 0; i < N2; i++) data_crc2[i] = data2[i];
    for(int i = 0; i < LEN; i++) data_crc2[N2 + i] = crc2[i];

    printf("CRC: ");
    for(int i = 0; i < LEN; i++) printf("%d", crc2[i]);
    printf("\n");

    printf("Данные + CRC: ");
    for(int i = 0; i < N2 + LEN; i++) printf("%d", data_crc2[i]);
    printf("\n");

    if(errors(N2, data_crc2, ost2))
        printf("Ошибка ");
    else
        printf("Ошибок нет ");

    printf("Остаток: ");
    for(int i = 0; i < LEN; i++) printf("%d", ost2[i]);
    printf("\n\n");

    int error = 0, not_error = 0;
    for(int i = 0; i < N2 + LEN; i++) {
        int test_data[N2 + LEN];
        for(int j = 0; j < N2 + LEN; j++)
            test_data[j] = data_crc2[j];
            test_data[i] ^= 1;
        if(errors(N2, test_data, ost2))
            error++;
        else
            not_error++;
    
    printf("%d", test_data[i]);
    }
    printf("\n Количество ошибок при искажении %d бит - %d\n", N2 + LEN, error);
    printf("Количество необнаруженных ошибок %d\n", not_error);
    return 0;
}
