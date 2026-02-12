#include <iostream>
#include <vector>
#include <stdint.h>
#include <math.h>
#include <stdio.h>
#include <windows.h>

//последовательность голда до 128 элементов
// Автоматизировнная проверак на псвевдо-случайность?
using namespace std;

vector<int16_t> gold_seq(vector<int16_t> first_m_seq, vector<int16_t> second_m_seq, int size){
    int max_num = pow(2, size) - 1;
    vector<int16_t> result_seq(max_num);

    for(int i = 0; i < max_num; i++){
        result_seq[i] = first_m_seq[i] ^ second_m_seq[i];
    }
    return result_seq;
}

vector<int16_t> m_sec(vector<int16_t> poly){
    vector<int16_t> registers = poly;
    int max_num = pow(2, registers.size()) - 1;

    vector<int16_t> result_seq;

    for(int i = 0; i < max_num; i++){
        result_seq.push_back(registers[4]);
        int16_t input = registers[2] ^ registers[4];
        for(int j = 4; j > 0; j--){
            registers[j] = registers[j-1];
        }
        registers[0] = input;
    }
    return result_seq;
}


vector<int16_t> my_m_sec(vector<int16_t> init_state){
    vector<int16_t> registers = init_state;
    int n = registers.size();
    int max_num = pow(2, n) - 1; 

    vector<int16_t> result_seq;

    for(int i = 0; i < max_num; i++){
        result_seq.push_back(registers.back());
        int16_t input = registers.back() ^ registers[3];
        // int16_t input = registers[5] ^ registers[3];
        
        for(int j = n-1; j > 0; j--){
            registers[j] = registers[j-1];
        }
        registers[0] = input;
    }
    return result_seq;
}

vector<int16_t> shift(vector<int16_t> arr, int shift){
    vector<int16_t> shifted(arr.size());
    int n = arr.size();
    for(int i = 0; i < arr.size(); i++){
        int index = (i - shift + n) % n;
        shifted[i] = arr[index];
    }
    return shifted;
}
int calc_correlation(vector<int16_t> orig, vector<int16_t> shifted){
    int corr = 0;
    int N = orig.size();
    for(int n = 0; n < N ; n++){
        corr += orig[n] * shifted[n];
    }
    return corr;
}

double calc_normal_correlation(vector<int16_t> orig, vector<int16_t> shifted){
    int x_n = 0, y_n = 0;
    int N = orig.size();
    for(int n = 0; n < N; n++){
        x_n += pow(orig[n], 2);
        y_n += pow(shifted[n], 2);
    }
    int corr = calc_correlation(orig, shifted);
    return corr / (sqrt(x_n) * sqrt(y_n));
}

double calc_autocorrelation(vector<int16_t> orig, vector<int16_t> shifted){
    int corr = 0;
    int N = orig.size();
    for(int n = 0; n < N ; n++){
        corr += (orig[n] == shifted[n]) ? 1 : -1;
    }
    return static_cast<double>(corr) / N;
}

void printTable(vector<int16_t> gold_sequence){
    cout << "Gold sequense" << endl;
    for(int i = 0; i < gold_sequence.size(); i++){
        cout << gold_sequence[i] << " ";
    }
    cout << endl;
    printf("shift \t | Sequence \t\t\t | Autocorrelation \n");
    printf("------------------------------------------------------- \n");
    for(int i = 0; i < gold_sequence.size(); i++){
        vector<int16_t> shifted_seq = shift(gold_sequence, i);
        double autocorrelation = calc_autocorrelation(gold_sequence, shifted_seq);

        printf("%2.d |", i);
        for(int16_t i : shifted_seq){
            printf("%d ", i);
        }
        printf("|");
        printf("%.6f", autocorrelation);
        printf("\n");
    }
    
}

void check_seq_prop(vector<int16_t> seq){
    int N = seq.size();

    int ps = N;
    int check_props = 0;

    int ones = 0;
    int zeros = 0;
    for(int bit: seq) bit == 0 ? zeros++ : ones++;

    if(abs(zeros - ones) <= 1) {
        printf("баланс 0 и 1 есть, первое свойство подтверждено\n");
        check_props++;
    }else {
        printf("баланса 0 и 1 нет\n");
    }

    vector<int> cycles_zero(ps);
    vector<int> cycles_one(ps);

    int current_run = 1;
    for(int i = 0; i <= N; i++){
        if(i < N && seq[i] == seq[i-1]){
            current_run++;
        } else {
            if(seq[i-1] == 1) {
                cycles_one[current_run]++;
            } else if(seq[i-1] == 0){
                cycles_zero[current_run]++;
            }
            current_run = 1;
        }
    }

    for(int i = 1; i < ps; i++) {
        if(cycles_one[i] != 0 || cycles_zero[i] != 0)printf("Длина %d: \t%d единиц \t%d нулей\n", i, cycles_one[i], cycles_zero[i]);
    }
    
    bool cycle_ok = true;
    for(int i = 1; i < ps; i++){
        if(abs(cycles_one[i - 1] * 2 - cycles_one[i]) > 2 || abs(cycles_zero[i - 1] * 2 - cycles_zero[i]) > 2 || abs(cycles_one[i] - cycles_zero[i]) > 2){
            cycle_ok = false;
        }
    }
    if(cycle_ok){
        printf("Свойство цикличности прошло\n");
        check_props++;
    } else {
        printf("Свойство цикличности не прошло, последовательность не псевдослучайная \n");
    }


    //vector<double> autocorrelation;
    vector<double> autocorrelation;
    bool same = true;
    for(int i = 1; i < seq.size(); i++){
        vector<int16_t> shifted_seq = shift(seq, i);
        // autocorrelation.push_back(calc_autocorrelation(seq, shifted_seq));
        autocorrelation.push_back(calc_autocorrelation(seq, shifted_seq));

    }
    for(int i = 0; i < autocorrelation.size(); i++)printf("%.2f ", autocorrelation[i]);
    double check = autocorrelation[0];
    for(int i = 1; i < autocorrelation.size();i++){
        if(abs(check - autocorrelation[i]) >= pow(10, -4)){
            same = false;
        }
        check = autocorrelation[i];
    }
    if(check){
        check_props++;
        printf("Автокорреляция на каждом свдиге примерно одинаковая \n");
    } else {
        printf("Автокорреляция на сдвигах различается \n");
    }

    check_props == 3 ? 
    printf("Последовательность является псевдослучайной, все условия выполнены\n"):
    printf("Последовательность НЕ является псвевдослучайной, условия не выполнены\n");
}

int main(){
    SetConsoleOutputCP(65001);
    SetConsoleCP(65001);
    // vector<int16_t> x_poly = {0, 1, 0, 0, 1};
    // vector<int16_t> y_poly = {1, 0, 0, 0, 0};

    // vector<int16_t> first_m_seq = m_sec(x_poly);
    // vector<int16_t> second_m_seq = m_sec(y_poly);

    // vector<int16_t> gold_sequence = gold_seq(first_m_seq, second_m_seq, 5);

    // printTable(gold_sequence);

    // vector<int16_t> my_x_poly = {0, 0, 0, 0, 0, 0, 1};
    // vector<int16_t> my_y_poly = {0, 0, 0, 0, 0, 1, 1};

    // vector<int16_t> my_first_m_seq = my_m_sec(my_x_poly);
    // vector<int16_t> my_second_m_seq = my_m_sec(my_y_poly);

    // vector<int16_t> my_gold_sequence = gold_seq(my_first_m_seq, my_second_m_seq, 7);
    vector<int16_t> my_gold_sequence = {1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 0, 0, 1, 1, 0 , 0, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1,0,0,0, 1,1,1,1, 0,0,0,0};
    // double correlation = calc_autocorrelation(my_gold_sequence, gold_sequence);

    // check_seq_prop(gold_sequence, x_poly.size());
    check_seq_prop(my_gold_sequence);

    // cout << "new Gold sequense" << endl;
    // for(int i = 0; i < my_gold_sequence.size(); i++){
    //     cout << my_gold_sequence[i] << " ";
    // }
    // printf("\n");
    // printf("\nCorrelation bw gold sequense and new gold sequense\n: %.6f", correlation);

    return 0;
}