# 单周期 MIPS CPU 设计说明

本工程实现一个单周期 MIPS 子集处理器，支持常用的 R/I/J 型指令，包含控制器、寄存器堆、指令/数据存储器、ALU、PC、扩展器等模块，并给出完整的测试程序与运行波形说明。

## 设计指令集

### 支持指令

- R 型：add/sub/and/or/slt（opcode=0，用 funct 区分）
- I 型：lw、sw、beq、addi
- J 型：j
- halt：自定义（opcode=0x3F），用于停机

### 控制信号定义

| 控制器输出 | 无效=0                    | 有效=1             |
| ---------- | ------------------------- | ------------------ |
| RegDst     | 选通rd端                  | 选通rt端           |
| RegWrite   | 寄存器堆置于读模式        | 寄存器堆置于写模式 |
| ALUSrc     | 选通寄存器堆的输出B       | 选通E（offset）    |
| PCSrc[1:0] | 00选择PC+4,01选择分支地址 | 10选择跳转         |
| MemRead    | 两者都为0时，存储器禁用   | 存储器置于读模式   |
| MemWrite   | 两者都为0时，存储器禁用   | 存储器置于写模式   |
| Mem2Reg    | 选通ALU的输出             | 选通存储器的输出   |
| Extend     | 执行零扩展                | 执行符号扩展       |
| ALUOp[2:0] | 参见ALU控制代码           |                    |
| beq_flag   | 分支类指令                |                    |
| j_flag     | 跳转类指令                |                    |

### 控制信号真值表

ALU编码：

- 000=ADD，001=SUB，010=AND，011=OR，100=SLT

| 指令 | Opcode | Funct  | RegWrite | RegDst | ALUSrc | MemRead | MemWrite | Mem2Reg | beq_flag | j_flag | ALUOp | Extend |
| ---- | ------ | ------ | -------: | -----: | -----: | ------: | -------: | ------: | -------: | -----: | ----- | ------ |
| add  | 000000 | 100000 |        1 |      0 |      0 |       0 |        0 |       0 |        0 |      0 | 000   | 0      |
| sub  | 000000 | 100010 |        1 |      0 |      0 |       0 |        0 |       0 |        0 |      0 | 001   | 0      |
| and  | 000000 | 100100 |        1 |      0 |      0 |       0 |        0 |       0 |        0 |      0 | 010   | 0      |
| or   | 000000 | 100101 |        1 |      0 |      0 |       0 |        0 |       0 |        0 |      0 | 011   | 0      |
| slt  | 000000 | 101010 |        1 |      0 |      0 |       0 |        0 |       0 |        0 |      0 | 100   | 0      |
| lw   | 100011 | xxxxxx |        1 |      1 |      1 |       1 |        0 |       1 |        0 |      0 | 000   | 1      |
| sw   | 101011 | xxxxxx |        0 |      1 |      1 |       0 |        1 |       0 |        0 |      0 | 000   | 1      |
| beq  | 000100 | xxxxxx |        0 |      1 |      0 |       0 |        0 |       0 |        1 |      0 | 001   | 1      |
| addi | 001000 | xxxxxx |        1 |      1 |      1 |       0 |        0 |       0 |        0 |      0 | 000   | 1      |
| j    | 000010 | xxxxxx |        0 |      1 |      0 |       0 |        0 |       0 |        0 |      1 | 000   | 0      |

### 相关部件说明

#### Register File：寄存器堆

CLK，时钟信号，下降沿触发

RST，复位信号，低电平有效

Wn，写使能信号

ReadRs，rs 寄存器地址输入端口

ReadRt，rt 寄存器地址输入端口

ReadDT，将数据写入的寄存器端口

WriteData，写入寄存器的数据输入端口

ReadA，rs 寄存器数据输出端口

ReadB，rt 寄存器数据输出端口

#### Instruction Memory：指令存储器

InstAddr，指令存储器地址输入端口

InstCode，指令存储器数据输出端口

#### Data Memory：数据存储器

CLK，时钟信号，下降沿触发

Addr，数据存储器地址输入端口

MemIn，数据存储器数据输入端口

MemOut，数据存储器数据输出端口

RD，读使能信号

WR，写使能信号

| RD   | WR   | 模式 |
| ---- | ---- | ---- |
| 0    | 1    | 写   |
| 1    | 0    | 读   |
| 0    | 0    | 锁定 |
| 1    | 1    | 无效 |

#### ALU：算术逻辑运算单元

ALUOp，运算类型

A，A数据输入端

B，B数据输入端

Result，ALU运算结果

Zero，运算结果标志

Sign，运算结果标志

#### PC：程序计数器

CLK，时钟信号，上升沿触发

RST，复位信号，低电平有效

EN，PC更改使能信号

NextAddr，下一条指令地址

CurAddr，当前指令地址

#### Control Unit：主控单元

Opcode，Funct，指令类型

Zero，ALU运算结果标志

Sign，ALU运算结果标志

EN，PC更改使能信号

#### Extender：16→32扩展器

Extend，控制信号

CurI，传入值

ExRes，扩展结果

## 工程概况

### 电路图

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251218194849703.png" alt="image-20251218194849703" style="zoom: 33%;" />

### 工程结构

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251218194912299.png" alt="image-20251218194912299" style="zoom:50%;" />



## 运行测试

### 测试程序

001000 00000 01000 00000 00000 000101  //0

001000 00000 01001 00000 00000 000011  //1

000000 01000 01001 01010 00000 100000  //2

000000 01000 01001 01011 00000 100010  //3

000000 01000 01001 01100 00000 100100  //4

000000 01000 01001 01101 00000 100101  //5

000000 01001 01000 01110 00000 101010  //6

101011 00000 01010 00000 00000 000000  //7

100011 00000 01111 00000 00000 000000  //8

000100 01111 01010 00000 00000 000001  //9

001000 00000 01111 00000 00000 000001  //10

000010 00000 00000 00000 00000 001101  //11

001000 00000 01111 00000 00000 000000  //12

111111 00000 00000 00000 00000 000000  //13

| 地址 | 汇编                       | 机器码     |
| ---- | -------------------------- | ---------- |
| 0    | addi $t0,$zero,5           | 0x20080005 |
| 1    | addi $t1,$zero,3           | 0x20090003 |
| 2    | add $t2,$t0,$t1            | 0x01095020 |
| 3    | sub $t3,$t0,$t1            | 0x01095822 |
| 4    | and $t4,$t0,$t1            | 0x01096024 |
| 5    | or $t5,$t0,$t1             | 0x01096825 |
| 6    | slt $t6,$t1,$t0            | 0x012A702A |
| 7    | sw $t2,0($zero)            | 0xAC0A0000 |
| 8    | lw $t7,0($zero)            | 0x8C0F0000 |
| 9    | beq $t7,$t2,+1             | 0x11EA0001 |
| 10   | addi $t7,$zero,1           | 0x200F0001 |
| 11   | j 13                       | 0x0800000D |
| 12   | addi $t7,$zero,0           | 0x200F0000 |
| 13   | halt（自定义 opcode=0x3F） | 0xFC000000 |



### 运行要点与结果摘要：

addi $t0,$zero,5：符号扩展 imm=5；ALU=0+5→$t0=5；PC=0x04

addi $t1,$zero,3：imm=3；ALU=0+3→$t1=3；PC=0x08

add $t2,$t0,$t1：ALUSrc=0、RegDst=rd；5+3=8→$t2=8；PC=0x0C

sub $t3,$t0,$t1：5-3=2→$t3=2；PC=0x10

and $t4,$t0,$t1：5 & 3 = 1→$t4=1；PC=0x14

or $t5,$t0,$t1：5 | 3 = 7→$t5=7；PC=0x18

slt $t6,$t1,$t0：3 < 5 → 1（有符号比较）→$t6=1；PC=0x1C

sw $t2,0($zero)：地址 0，写数据 8；PC=0x20

lw $t7,0($zero)：地址 0，读数据 8→$t7=8；PC=0x24

beq $t7,$t2,+1：8-8=0→Zero=1，分支成立；PC 从 0x24 跳到 0x2C（PC+4 + 4），跳过地址 10 的 addi

j 13：跳转目标 {PC+4[31:28], inst[25:0], 00} = 13*4 = 0x34；PC=0x34，跳过地址 12 的 addi

halt：EN=0，PC 停止更新（保持 0x34），CPU 停机

### 测试结果

#### addi $t0,$zero,5

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101252800.png" alt="image-20251223101252800" style="zoom: 50%;" />

- ControlUnit：I 型，加法；RegDst=1，ALUSrc=1，Extend=1(符号扩展)，ALUOp=ADD，MemRead=0，MemWrite=0，Mem2Reg=0，RegWrite=1，PCSrc=00，EN=1
- RegisterFile：读 $0=0，$rt=$8
- Extender：imm=5 → 0x0000_0005
- ALU：0 + 5 → 0x00000005，Zero=0
- DataMemory：不访问
- 写回：WriteReg=$8，WriteData=ALU_result=5 → $t0=5
- PC：Next=PC+4=0x04

#### addi $t1,$zero,3

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101317714.png" alt="image-20251223101317714" style="zoom:50%;" />

- 控制与数据流同上，imm=3 → $t1=3
- PC：Next=0x08

#### add $t2,$t0,$t1

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101341809.png" alt="image-20251223101341809" style="zoom: 50%;" />

- ControlUnit：R 型；RegDst=0，ALUSrc=0，ALUOp=ADD，RegWrite=1，Mem2Reg=0，PCSrc=00
- RegisterFile：ReadA=$t0=5，ReadB=$t1=3，WriteReg=$rd=$10
- ALU：5+3=8
- 写回：$t2=8
- PC：Next=0x0C

#### sub $t3,$t0,$t1

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101409936.png" alt="image-20251223101409936" style="zoom: 50%;" />

- ControlUnit：R 型；ALUOp=SUB
- ALU：5-3=2，Zero=0
- 写回：$t3=2
- PC：Next=0x10

#### and $t4,$t0,$t1

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101431704.png" alt="image-20251223101431704" style="zoom:50%;" />

R 型；ALUOp=AND；ALU：5&3=1；写回 $t4=1；PC+4=0x14

#### or $t5,$t0,$t1

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101545928.png" alt="image-20251223101545928" style="zoom:50%;" />

R 型；ALUOp=OR；ALU：5|3=7；写回 $t5=7；PC+4=0x18

#### slt $t6,$t1,$t0

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101605085.png" alt="image-20251223101605085" style="zoom:50%;" />

- R 型；ALUOp=SLT（有符号比较）
- ALU：3 < 5 → 1；写回 $t6=1；PC+4=0x1C

#### sw $t2,0($zero)

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101625551.png" alt="image-20251223101625551" style="zoom:50%;" />

- I 型存储；RegWrite=0，MemWrite=1，MemRead=0，ALUSrc=1，Extend=1，ALUOp=ADD，PCSrc=00
- 地址生成：ALU=0 + 0 = 0
- DataMemory：写地址 0（字对齐），写数据=ReadB=$t2=8
- 写回：无；PC+4=0x20

#### lw $t7,0($zero)

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101640192.png" alt="image-20251223101640192" style="zoom:50%;" />

- I 型加载；RegDst=1，RegWrite=1，MemRead=1，MemWrite=0，ALUSrc=1，Extend=1，ALUOp=ADD，Mem2Reg=1
- 地址生成：ALU=0 + 0 = 0
- DataMemory：读地址 0 → DataOut=8
- 写回：WriteData=DataOut → $t7=8
- PC：Next=0x24

#### beq $t7,$t2,+1

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101657067.png" alt="image-20251223101657067" style="zoom:50%;" />

- 分支；RegWrite=0，MemRead=0，MemWrite=0，ALUSrc=0，Extend=1，ALUOp=SUB
- ALU：8-8=0 → Zero=1
- PCAdderBeq：PC+4=0x28，imm=+1 → (imm<<1)=0x4；NextAddrBeq=0x2c，分支成立，PCSrc=01
- 写回/存储：无

#### addi $t7,$zero,1

该指令被beq跳过

#### j 13

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101713895.png" alt="image-20251223101713895" style="zoom:50%;" />

- 跳转；RegWrite=0，MemRead/Write=0，PCSrc='b10=2
- PCAdderDir：目标 = {PC+4[31:28], inst[25:0], 2’b00} = 13*4=0x34
- NextIAddr=0x34；位于 0x30 的 addi 被跳过

#### addi $t7,$zero,0

该指令被j跳过

#### halt

运行信息如下：

<img src="C:\Users\22876\AppData\Roaming\Typora\typora-user-images\image-20251223101730851.png" alt="image-20251223101730851" style="zoom:50%;" />

- ControlUnit：EN=0，其余写使能清零
- PC：因 EN=0 不再更新（PC 保持 0x34），CPU 停机
