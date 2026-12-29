// NPU-like tile
package np; parameter int L=4; typedef enum logic [1:0] {NOP,MAC,ADD,MAX} op_e; typedef struct packed {op_e op; logic last; logic [L-1:0] mask; logic [4:0] shift;} cmd_t;
 typedef struct packed {logic signed [15:0] v; logic ov;} res_t;
 function automatic res_t rnd(input logic signed [31:0] x, input logic [4:0] s); logic signed [31:0] t; logic signed [31:0] half; half = s==0 ? 0 : 32'sd1 <<< (s-1); t = (x+half) >>> s; rnd.ov = (t>32767)||(t<-32768); rnd.v = t>32767?16'sh7fff:t<-32768?16'sh8000:t[15:0]; endfunction endpackage
module lane import np::*; (input logic clk, rst_n, input cmd_t c, input logic v, m, input logic signed [15:0] a,b, output res_t r, output logic signed [31:0] acc);
 logic signed [31:0] n; always_comb begin n=acc; unique case (c.op) MAC: n=acc+a*b; ADD: n=acc+(32'(a)+32'(b)); MAX: n = a>b?32'(a):32'(b); default:; endcase end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) acc<='0; else if (v&m) acc<=c.last?'0:n;
 assign r=rnd(n,c.shift); endmodule
module t import np::*; (input logic clk, rst_n, input cmd_t c, input logic v, input logic [L-1:0][15:0] a,b, output res_t [L-1:0] r, output logic signed [33:0] sum);
 logic signed [31:0] acc [L]; for (genvar i=0;i<L;i++) lane u(.clk,.rst_n,.c,.v,.m(c.mask[i]),.a(a[i]),.b(b[i]),.r(r[i]),.acc(acc[i]));
 always_comb begin sum='0; foreach(acc[i]) sum+=acc[i]; end endmodule