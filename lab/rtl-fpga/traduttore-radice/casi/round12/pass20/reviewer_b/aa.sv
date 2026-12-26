package cfg_pkg; typedef struct packed {logic [7:0] data_w; logic [7:0] tag_w; logic [15:0] base;} cfg_t; localparam cfg_t CFG='{data_w:8'd200,tag_w:8'd100,base:16'hfff0}; typedef enum logic [1:0] {CH0,CH1,CH2,CH3} ch_t; endpackage
module sub #(parameter int W=8, parameter logic [31:0] BASE=0, parameter int CHN=0)(output [31:0] w,b,c); logic [W-1:0] v; assign w=$bits(v); assign b=BASE; assign c=CHN; endmodule
module t_aa(output [31:0] y1,y2,y3,e1,e2,e3); import cfg_pkg::*; sub #(.W(CFG.data_w+CFG.tag_w),.BASE(CFG.base+16'h20),.CHN(CH3+CH2)) u(y1,y2,y3); assign e1=300; assign e2=32'h10010; assign e3=5; endmodule
module arr #(parameter logic [7:0] ID=0, parameter int NEXT=0)(output [31:0] o); assign o=NEXT; endmodule
module t_ab(output [31:0] y1,e1); localparam logic [2:0][3:0] LEN={4'd9,4'd8,4'd7}; arr #(.NEXT(LEN[0]+LEN[1]+LEN[2])) u(y1); assign e1=24; endmodule
