module c2(input clk, rst, input [3:0] cmd, input [31:0] x, y, input go, output logic busy, output logic [63:0] res, output logic ov, z, neg);
 typedef enum logic [2:0] {IDLE, MUL, DIV, SHF, DONE} st_t; st_t st, nx; logic [5:0] n; logic [64:0] acc; logic [31:0] dv; logic sg;
 wire [31:0] ax = x[31] && cmd[3] ? -x : x; wire [31:0] ay = y[31] && cmd[3] ? -y : y; wire [32:0] t = acc[63:31] - {1'b0,dv};
 always_comb begin nx=st; unique case (st) IDLE: if (go) nx = cmd[1:0]==0 ? MUL : cmd[1:0]==1 ? DIV : cmd[1:0]==2 ? SHF : DONE; MUL, DIV: if (n==31) nx=DONE; SHF: if (n[4:0]==dv[4:0]) nx=DONE; DONE: nx=IDLE; default: nx=IDLE; endcase end
 always_ff @(posedge clk or posedge rst) if (rst) begin st<=IDLE; n<='0; acc<='0; dv<='0; sg<=0; res<='0; end else begin st<=nx; n <= st==IDLE ? '0 : n+1'b1;
  case (st) IDLE: begin acc<={33'd0,ax}; dv<= cmd[1:0]==2 ? y : ay; sg<=cmd[3]&(x[31]^y[31]); end MUL: acc <= {({1'b0,acc[63:32]} + (acc[0]?{1'b0,dv}:33'd0)), acc[31:1]} >> 0; DIV: acc <= t[32] ? {acc[63:0],1'b0} : {t[32:0],acc[30:0],1'b1}; SHF: if (n[4:0]!=dv[4:0]) acc<={1'b0,acc[63:0]}<<1; DONE: res<= sg ? -acc[63:0] : acc[63:0]; default:; endcase end
 assign busy = st!=IDLE; assign z = res=='0; assign neg = res[63]; assign ov = $signed(res) != $signed(res[31:0]); endmodule
