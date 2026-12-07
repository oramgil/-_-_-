#include<iostream>
#include<string>
#include<regex>
#include<string>
#include<sstream>
#include <bitset>
#include <fstream>
#include <cstdint>
using namespace std;
#define tokens vector<string>
#define INF 99999999
#define TEXTSTART 0x10000
#define DATASTART TEXTSTART+coord+(16-coord%16)%16
// 파서 만들필요 없음... 애초에 연산 파스 트리를 만들정도의 복잠한 명령어 조합X
enum class FORMAT{
    R, I, S, B, U, J
};

typedef struct labelset{
    string l;
    int coord;
    labelset *next;

    labelset(string l_input, int coord_input) : l(l_input), coord(coord_input),next(nullptr) {}
} lbs;
int _labelToCoordinate(lbs *labelmap, string l){
    if(labelmap==nullptr) return INF;
    if(labelmap->l==l) return labelmap->coord;
    return _labelToCoordinate(labelmap->next, l);
}
lbs *_inputLabel(lbs *labelmap, string l,int coor, int startorjustnum){
    if(labelmap==nullptr) return new lbs(l, coor + startorjustnum); 
    if(labelmap->l == l ) return labelmap; // 이미 지정된 라벨이 또 들어올까? 걍 에런데
    labelmap->next = _inputLabel(labelmap->next, l, coor ,startorjustnum);
    return labelmap;
}


int64_t __stringToInteger_internalFunc(int end, string operand, int base){
    int64_t forreturn = 0, junk=1;
    for(int i=operand.length()-1; i>=end; i--){
        if(operand[i]-'a'>=0) forreturn+=(int(operand[i])-'a' + 10) * junk;
        else forreturn+=(int(operand[i])-'0') * junk;
        junk *= base;
    }
    return forreturn;
}
int64_t _stringToInteger(string input){
    int sign = 1,st = 0;
    if(input[0] == '-') sign = -1;
    if(input[0] == '+' || input[0] == '-') st=1;

    if(input.length()>=2+st){
        if(input[1+st]=='b') return __stringToInteger_internalFunc(2+st,input,2) * sign;
        if(input[1+st]=='o') return __stringToInteger_internalFunc(2+st,input,8) * sign;
        if(input[1+st]=='x') return __stringToInteger_internalFunc(2+st, input, 16) * sign;
        return __stringToInteger_internalFunc(st,input,10) * sign;
    }
    return (int(input[st])-int('0'))*sign;
}
int _partsToNum(lbs *labelmap,string input){ //<레지스터 주소> 및 <라벨 주소> 및 <imm> 반환
    //레지스터 주소
    if(input=="zero"||input=="x0") return 0;
    if(input=="ra"||input=="x1") return 1;
    if(input=="sp"||input=="x2") return 2;
    if(input=="gp"||input=="x3") return 3;
    if(input=="tp"||input=="x4") return 4;
    if(input=="t0"||input=="x5") return 5;
    if(input=="t1"||input=="x6") return 6;
    if(input=="t2"||input=="x7") return 7;
    if(input=="s0"||input=="x8") return 8;
    if(input=="s1"||input=="x9") return 9;
    if(input=="a0"||input=="x10") return 10;
    if(input=="a1"||input=="x11") return 11;
    if(input=="a2"||input=="x12") return 12;
    if(input=="a3"||input=="x13") return 13;
    if(input=="a4"||input=="x14") return 14;
    if(input=="a5"||input=="x15") return 15;
    if(input=="a6"||input=="x16") return 16;
    if(input=="a7"||input=="x17") return 17;
    if(input=="s2"||input=="x18") return 18;
    if(input=="s3"||input=="x19") return 19;
    if(input=="s4"||input=="x20") return 20;
    if(input=="s5"||input=="x21") return 21;
    if(input=="s6"||input=="x22") return 22;
    if(input=="s7"||input=="x23") return 23;
    if(input=="s8"||input=="x24") return 24;
    if(input=="s9"||input=="x25") return 25;
    if(input=="s10"||input=="x26") return 26;
    if(input=="s11"||input=="x27") return 27;
    if(input=="t3"||input=="x28") return 28;
    if(input=="t4"||input=="x29") return 29;
    if(input=="t5"||input=="x30") return 30;
    if(input=="t6"||input=="x31") return 31;

    //라벨주소
    int junk = _labelToCoordinate(labelmap, input);
    if(junk!=INF) return junk;

    //imm 0b or 0o or 10진수 or 0x
    return _stringToInteger(input);
}
uint32_t __funcThreeSub(lbs *labelmap, FORMAT f, int func7, int func3, int icode  , string arg1 , string arg2 , string arg3 = "",int pc = 0){
    int arg1_e, arg2_e, arg3_e;
    uint32_t arg1_i, arg2_i, arg3_i;
    arg1_e = _partsToNum(labelmap, arg1);
    arg2_e = _partsToNum(labelmap, arg2);
    if(f == FORMAT::J && _labelToCoordinate(labelmap, arg2) != INF) arg2_e -= pc;

    arg1_i = uint32_t(arg1_e);
    arg2_i = uint32_t(arg2_e);
    
    if(f == FORMAT::U) return (arg2_i << 12) + (arg1_i << 7) + icode;
    if(f == FORMAT::J) return ((arg2_i & 0x100000) << 11) + ((arg2_i & 0x0007FE) << 20) + ((arg2_i & 0x000800) << 9) + (arg2_i & 0x0FF000) + (arg1_i << 7) + icode;

    arg3_e = _partsToNum(labelmap, arg3);
    if(f == FORMAT::B && _labelToCoordinate(labelmap, arg3) != INF)arg3_e -= pc;
    
    arg3_i = uint32_t(arg3_e);

    if(f == FORMAT::R) return (func7 << 25) + (arg3_i << 20) + (arg2_i << 15) + (func3 << 12) + (arg1_i << 7) + icode;
    if(f == FORMAT::I) return (func7 << 25) + (arg3_i << 20) + (arg2_i << 15) + (func3 << 12) + (arg1_i << 7) + icode;
    if(f == FORMAT::S) return ((arg2_i & 0b111111100000) << 20) + (arg1_i << 20) + (arg3_i << 15) + (func3 << 12) + ((arg2_i & 0b11111) << 7) + icode;
    if(f == FORMAT::B) return ((arg3_i & 0x1000) << 19) + ((arg3_i & 0x07E0) << 20) + (arg2_i << 20) + (arg1_i << 15) + (func3 << 12) + ((arg3_i & 0x001E) << 7) + ((arg3_i & 0x0800) >> 4) + icode;
}
int _funcThree(tokens input,int start, lbs *labelmap,int pc){
    // 진짜 세상 무식한 방법.. 하지만 가장 확실한
    // 딕셔너리로 구현하는게 빠르긴함

    if(input[start]=="ecall") return 0x00000073;
    if(input[start]=="ebreak") return 0x00100073;
    if(input[start]=="fence") return 0x0ff0000f;

    string arg1 = input[start+1], arg2 = input[start+2];

    if(input[start]=="lui") return __funcThreeSub(labelmap, FORMAT::U, 0, 0, 0b0110111, arg1, arg2);
    if(input[start]=="auipc") return __funcThreeSub(labelmap, FORMAT::U, 0, 0, 0b0010111, arg1, arg2);

    if(input[start]=="jal") return __funcThreeSub(labelmap, FORMAT::J, 0, 0, 0b1101111, arg1, arg2,"",pc);

    //if(input[start]=="li") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b000, 0b0010011, arg1, "x0", arg2);
    
    string arg3 = input[start + 3];
// cs3
    if(input[start]=="add") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b000, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="sub") return __funcThreeSub(labelmap,FORMAT::R, 0b0100000, 0b000, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="sll") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b001, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="slt") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b010, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="sltu") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b011, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="xor") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b100, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="srl") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b101, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="sra") return __funcThreeSub(labelmap,FORMAT::R, 0b0100000, 0b101, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="or") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b110, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="and") return __funcThreeSub(labelmap,FORMAT::R, 0b0000000, 0b111, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="mul") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b000, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="mulh") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b001, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="mulhsu") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b010, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="mulhu") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b011, 0b0110011, arg1, arg2, arg3);
    if(input[start]=="div") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b100, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="divu")return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b101, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="rem") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b110, 0b0110011,arg1, arg2, arg3);
    if(input[start]=="remu") return __funcThreeSub(labelmap,FORMAT::R, 0b0000001, 0b111, 0b0110011,arg1, arg2, arg3);

    if(input[start]=="addi") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b000, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="slti") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b010, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="sltiu") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b011, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="xori") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b100, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="ori") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b110, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="andi") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b111, 0b0010011, arg1, arg2, arg3);
    
    
    if(input[start]=="slli") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b001, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="srli") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b101, 0b0010011, arg1, arg2, arg3);
    if(input[start]=="srai") return __funcThreeSub(labelmap,FORMAT::I, 0b0100000, 0b101, 0b0010011, arg1, arg2, arg3); // ?


    if(input[start]=="lb") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b000, 0b0000011, arg1, arg3, arg2);
    if(input[start]=="lh") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b001, 0b0000011, arg1, arg3, arg2);
    if(input[start]=="lw") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b010, 0b0000011, arg1, arg3, arg2);
    if(input[start]=="lbu") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b100, 0b0000011, arg1, arg3, arg2);
    if(input[start]=="lhu") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b101, 0b0000011, arg1, arg3, arg2);
    if(input[start]=="jalr") return __funcThreeSub(labelmap,FORMAT::I, 0, 0b000, 0b1100111, arg1, arg3, arg2);

    
    if(input[start]=="sb") return __funcThreeSub(labelmap,FORMAT::S, 0, 0b000, 0b0100011, arg1, arg2, arg3);
    if(input[start]=="sh") return __funcThreeSub(labelmap,FORMAT::S, 0, 0b001, 0b0100011, arg1, arg2, arg3);
    if(input[start]=="sw") return __funcThreeSub(labelmap,FORMAT::S, 0, 0b010, 0b0100011, arg1, arg2, arg3);


    if(input[start]=="beq") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b000, 0b1100011, arg1, arg2, arg3,pc);
    if(input[start]=="bne") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b001, 0b1100011, arg1, arg2, arg3,pc);
    if(input[start]=="blt") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b100, 0b1100011, arg1, arg2, arg3,pc);
    if(input[start]=="bge") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b101, 0b1100011, arg1, arg2, arg3,pc);
    if(input[start]=="bltu") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b110, 0b1100011, arg1, arg2, arg3,pc);
    if(input[start]=="bgeu") return __funcThreeSub(labelmap,FORMAT::B, 0, 0b111, 0b1100011, arg1, arg2, arg3,pc);

    return INF;
}
tokens _normalRecognizer(const string& input){ 
    regex pattern(
        R"((\bx(?:[0-9]|[12][0-9]|3[01])\b(?!:))|([+-]?\b(?:0x[0-9a-f]+|0b[01]+|0o[0-7]+|[0-9]+)\b)|(\b[a-zA-Z_][a-zA-Z_0-9]*\b(?!:)))"
    );
    
    tokens output;

    for(auto it = sregex_iterator(input.begin(), input.end(), pattern);
        it != sregex_iterator(); ++it){
        output.push_back(it->str());
    }
    return output;
}
string _labelRecognizer(const string& input){
    static const regex pattern(R"(^\s*([a-zA-Z_][a-zA-Z0-9_]*):)");
    smatch match;

    if(regex_search(input, match, pattern))
        return match[1].str();

    return "";
}
vector<string> splitLine(const string& input){
    stringstream ss(input);
    string line;
    vector<string> result;

    while(getline(ss, line, '\n')){
        result.push_back(line);
    }

    return result;
}
struct textdatabss{
    vector<string> text, data, bss;
};
textdatabss _part0(vector<string> splitedinput, lbs *&labelmap){
    vector<string> text, bss, data;
    int flag = 0;
    tokens o;
    for(int i=0; i<splitedinput.size(); i++){
        o = _normalRecognizer(splitedinput[i]);
        if(!o.empty() && o[0] == "equ") labelmap = _inputLabel(labelmap, o[1], _stringToInteger(o[2]), 0);
        else if(!o.empty() && o[0] == "text") flag = 0;
        else if(!o.empty() && o[0] == "data") flag = 1;
        else if(!o.empty() && o[0] == "bss") flag = 2;
        else if(flag == 0) text.push_back(splitedinput[i]);
        else if(flag == 1) data.push_back(splitedinput[i]);
        else bss.push_back(splitedinput[i]);
    }
    return {text, data, bss};
}
int _part1Label(vector<string> splitedinput, lbs *&labelmap){
    string o;
    int coord = 0;
    labelmap = _inputLabel(labelmap,"_stack_top",0x40000,0);
    for(int i=0; i<splitedinput.size(); i++){
        o = _labelRecognizer(splitedinput[i]);
        if(o!="") labelmap = _inputLabel(labelmap, o, coord,TEXTSTART);
        if(_normalRecognizer(splitedinput[i]).empty() == false ){
            tokens j = _normalRecognizer(splitedinput[i]);
            if(j[0] == "li") coord+=8;
            else coord+=4; //실제 행이 명령어가 있을때 명령어 주소 증가
        }
    }
    return coord;

}
int _part1Data(vector<string> splitedinput, lbs *&labelmap,int datastart){
    string o;
    int coord = 0;
    for(int i=0; i<splitedinput.size(); i++){
        o = _labelRecognizer(splitedinput[i]);
        if(o!=""){
            coord+= (16-coord%16)%16;
            labelmap = _inputLabel(labelmap, o, coord,datastart);
        }
        if(_normalRecognizer(splitedinput[i]).empty() == false ){
            tokens j = _normalRecognizer(splitedinput[i]);
            if(j[0] == "word") coord+=4 * (j.size()-1);
            else if(j[0] == "half") coord+=2 * (j.size()-1);
            else if(j[0] == "byte") coord+=1 * (j.size()-1);
        }
    }
    return coord;

}
void _part2Data(ofstream &file,vector<string> splitedinput, lbs *&labelmap,int datastart){
    string o;
    int coord = 0;
    for(int i=0; i<splitedinput.size(); i++){
        o = _labelRecognizer(splitedinput[i]);
        if(o!=""){
            int padding = (16-coord%16)%16;
            for(int k=0; k<padding; k++) file.put(0x00);
            coord+=padding;
        }
        if(_normalRecognizer(splitedinput[i]).empty() == false ){
            tokens j = _normalRecognizer(splitedinput[i]);
            if(j[0] == "word"){
                for(int k=1; k<j.size(); k++){
                    uint32_t junk = _labelToCoordinate(labelmap,j[k]);
                    if(junk==INF) junk = _stringToInteger(j[k]);
                    for(int l=0; l<4; l++)
                        file.put(static_cast<char>((junk >> (8*l)) & 0xFF));
                    coord+=4;
                }
            }
            else if(j[0] == "half"){
                for(int k=1; k<j.size(); k++){
                    uint32_t junk = _labelToCoordinate(labelmap,j[k]);
                    if(junk==INF) junk = _stringToInteger(j[k]);
                    for(int l=0; l<2; l++)
                        file.put(static_cast<char>((junk >> (8*l)) & 0xFF));
                    coord+=2;
                }
            }
            else if(j[0] == "byte"){
                for(int k=1; k<j.size(); k++){
                    uint32_t junk = _labelToCoordinate(labelmap,j[k]);
                    if(junk==INF) junk = _stringToInteger(j[k]);
                    for(int l=0; l<1; l++)
                        file.put(static_cast<char>((junk >> (8*l)) & 0xFF));
                    coord+=1;
                }
            }
        }
    }

}
void _part2Text(ofstream &file,vector<string> splitedinput, lbs *labelmap){
    tokens o;
    int pc = TEXTSTART;

    for(int i=0; i<splitedinput.size(); i++){
        o = _normalRecognizer(splitedinput[i]);

        if(o.empty()) continue;

        uint32_t code;
        if(o[0] == "li"){
            int junk = _labelToCoordinate(labelmap,o[2]);
            if(junk==INF) junk = _stringToInteger(o[2]);
            
            o[0] = "lui";
            o[2] = to_string(((int64_t(junk) + 0x800) >>12 ) & 0xFFFFF );
            code = _funcThree(o, 0, labelmap,pc);
            for(int j=0; j<4; j++)
                file.put(static_cast<char>((code >> (8*j)) & 0xFF));
            pc+=4;
            o[2] = o[1];
            o[0] = "addi";
            o.push_back(to_string(junk & 0xfff));
        }
        code = _funcThree(o, 0, labelmap,pc);
        pc+=4;

        if(code == INF){
            cout <<" 지원하지 않아용 " <<endl;
            return;
        }

        // Little Endian 방식으로 파일 저장
        for(int j=0; j<4; j++)
            file.put(static_cast<char>((code >> (8*j)) & 0xFF));
    }

}
int main(){

    string input = "li t1, 0b1010101010";
    lbs *labelmap =nullptr;
    ofstream file("prog.bin", ios::binary);
    ifstream rfile("assemble.s");
    int coord;

    stringstream buf;
    buf<<rfile.rdbuf();
    input = buf.str();

    //part-1 입력 줄단위 분리

    vector<string> splitedinput = splitLine(input);

    //part0 test , data , bss 영역 분리

    textdatabss everything = _part0(splitedinput,labelmap);
    
    //part1 라벨 좌표 계산

    coord = _part1Label(everything.text,labelmap);
    _part1Data(everything.data,labelmap,DATASTART);


    //part2 실제 변환
    _part2Text(file,everything.text, labelmap);
    for(int k=0; k<(16-coord%16)%16; k++) file.put(0x00);
    _part2Data(file,everything.data, labelmap,DATASTART);

    file.close();

    return 0;
}