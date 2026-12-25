// wide carry through function/task/array/struct/ternary
module a1(input clk, input [63:0] a, b, input c, input [1:0] s, output logic y0, y1, y2, y3, y4, output logic [7:0] n, output logic [64:0] acc);
 typedef struct packed {logic co; logic [63:0] v;} r_t; function automatic r_t add(input [63:0] p, q, input ci); return {1'b0,p}+{1'b0,q}+65'(ci); endfunction
 r_t r [4]; always_comb begin r[0]=add(a,b,c); r[1]=add(a,~b,1'b1); r[2]=add(~a,b,1'b1); r[3]=add(b,b,c); end
 assign y0 = r[s].co ^ c; assign y1 = r[1].co ? c : ~c; assign y2 = (r[1].co | c) == r[2].co; assign y3 = ^{r[0].co, r[3].co, c}; assign y4 = !(r[1].co) && (r[1].v != 0);
 assign n = {8{r[1].co ^ s[0]}} & a[7:0]; always_ff @(posedge clk) begin acc <= {1'b0,acc[63:0]} + a; if (acc[64] ^ c) acc[7:0] <= b[7:0]; end endmodule
