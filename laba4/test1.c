#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <math.h>
#include <windows.h>

// Вычисление степени числа
int pow2(int n) {
    int res = 1;
    for (int i = 0; i < n; i++) res *= 2;
    return res;
}

// Генерация последовательности Голда
int16_t* gold_seq(int16_t* seq1, int16_t* seq2, int size) {
    int max_num = pow2(size) - 1;
    int16_t* result_seq = (int16_t*)malloc(max_num * sizeof(int16_t));
    for (int i = 0; i < max_num; i++) {
        result_seq[i] = seq1[i] ^ seq2[i];
    }
    return result_seq;
}

// Генератор m-секвенций (5 регистров)
int16_t* m_sec(int16_t* poly, int poly_size) {
    int n = poly_size;
    int max_num = pow2(n) - 1;
    int16_t* registers = (int16_t*)malloc(n * sizeof(int16_t));
    int16_t* result_seq = (int16_t*)malloc(max_num * sizeof(int16_t));

    for (int i = 0; i < n; i++) registers[i] = poly[i];

    for (int i = 0; i < max_num; i++) {
        result_seq[i] = registers[4];
        int16_t input = registers[2] ^ registers[4];
        for (int j = 4; j > 0; j--) {
            registers[j] = registers[j-1];
        }
        registers[0] = input;
    }

    free(registers);
    return result_seq;
}

// Генератор m-секвенций для произвольного числа регистров
int16_t* my_m_sec(int16_t* init_state, int n) {
    int max_num = pow2(n) - 1;
    int16_t* registers = (int16_t*)malloc(n * sizeof(int16_t));
    int16_t* result_seq = (int16_t*)malloc(max_num * sizeof(int16_t));

    for (int i = 0; i < n; i++) registers[i] = init_state[i];

    for (int i = 0; i < max_num; i++) {
        result_seq[i] = registers[n-1];
        int16_t input = registers[n-1] ^ registers[3];
        for (int j = n-1; j > 0; j--) {
            registers[j] = registers[j-1];
        }
        registers[0] = input;
    }

    free(registers);
    return result_seq;
}

// Циклический сдвиг массива
int16_t* shift(int16_t* arr, int size, int shift_val) {
    int16_t* shifted = (int16_t*)malloc(size * sizeof(int16_t));
    for (int i = 0; i < size; i++) {
        int index = (i - shift_val + size) % size;
        shifted[i] = arr[index];
    }
    return shifted;
}

// Вычисление автокорреляции
double calc_autocorrelation(int16_t* orig, int16_t* shifted, int N) {
    int corr = 0;
    for (int i = 0; i < N; i++) {
        corr += (orig[i] == shifted[i]) ? 1 : -1;
    }
    return (double)corr / N;
}

// Вывод таблицы последовательности и автокорреляции
void printTable(int16_t* gold_sequence, int size) {
    printf("Gold sequence:\n");
    for (int i = 0; i < size; i++) printf("%d ", gold_sequence[i]);
    printf("\n");

    printf("shift \t | Sequence \t\t | Autocorrelation\n");
    printf("-------------------------------------------------------\n");
    for (int i = 0; i < size; i++) {
        int16_t* shifted_seq = shift(gold_sequence, size, i);
        double autocorr = calc_autocorrelation(gold_sequence, shifted_seq, size);

        printf("%2d | ", i);
        for (int j = 0; j < size; j++) printf("%d ", shifted_seq[j]);
        printf("| %.6f\n", autocorr);

        free(shifted_seq);
    }
}

void check_seq_prop(int16_t* seq, int size) {
    int ones = 0, zeros = 0;
    for (int i = 0; i < size; i++) seq[i] == 0 ? zeros++ : ones++;

    int check_props = 0;
    if (abs(zeros - ones) <= 1) {
        printf("Баланс 0 и 1 есть, первое свойство подтверждено\n");
        check_props++;
    } else {
        printf("Баланса 0 и 1 нет\n");
    }

    int ps = size + 1;
    int* cycles_zero = (int*)calloc(ps, sizeof(int));
    int* cycles_one  = (int*)calloc(ps, sizeof(int));

    int current_run = 1;
    for (int i = 1; i <= size; i++) {
        if (i < size && seq[i] == seq[i-1]) {
            current_run++;
        } else {
            if (seq[i-1] == 1) cycles_one[current_run]++;
            else cycles_zero[current_run]++;
            current_run = 1;
        }
    }

    for (int i = 1; i < ps; i++) {
        if (cycles_one[i] != 0 || cycles_zero[i] != 0)
            printf("Длина %d: \t%d единиц \t%d нулей\n", i, cycles_one[i], cycles_zero[i]);
    }

    int cycle_ok = 1;
    for (int i = 1; i < ps; i++) {
        if (abs(cycles_one[i-1]*2 - cycles_one[i]) > 2 ||
            abs(cycles_zero[i-1]*2 - cycles_zero[i]) > 2 ||
            abs(cycles_one[i] - cycles_zero[i]) > 2) {
            cycle_ok = 0;
            break;
        }
    }

    if (cycle_ok) {
        printf("Свойство цикличности прошло\n");
        check_props++;
    } else {
        printf("Свойство цикличности не прошло, последовательность не псевдослучайная\n");
    }

    double* autocorrelation = (double*)malloc((size-1) * sizeof(double));
    for (int i = 1; i < size; i++) {
        int16_t* shifted_seq = shift(seq, size, i);
        autocorrelation[i-1] = calc_autocorrelation(seq, shifted_seq, size);
        free(shifted_seq);
    }

    int same = 1;
    double check = autocorrelation[0];
    for (int i = 1; i < size-1; i++) {
        if (fabs(check - autocorrelation[i]) >= 1e-4) same = 0;
        check = autocorrelation[i];
    }

    if (same) {
        printf("Автокорреляция на каждом сдвиге примерно одинаковая\n");
        check_props++;
    } else {
        printf("Автокорреляция на сдвигах различается\n");
    }

    if (check_props == 3)
        printf("Последовательность является псевдослучайной, все условия выполнены\n");
    else
        printf("Последовательность НЕ является псевдослучайной, условия не выполнены\n");

    free(cycles_zero);
    free(cycles_one);
    free(autocorrelation);
}


int main() {
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);

    int x_poly = {0,1,0,1,0};
    int y_poly = {1,0,0,0,1};

    int16_t my_gold_sequence[] = {1,0,1,0,1,0,1,0,1,1,0,0,1,1,0,0,1,1,0,0,1,1,0,0,1,1,1,0,0,0,1,1,1,0,0,0,1,1,1,1,0,0,0,0};
    int size = sizeof(my_gold_sequence)/sizeof(my_gold_sequence[0]);

    printTable(my_gold_sequence, size);
    check_seq_prop(my_gold_sequence, size);

    return 0;
}
