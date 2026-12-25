typedef struct packed { logic [3:0] hi; logic signed [3:0] lo; } st_t;
typedef enum logic [1:0] {A=0,B=1,C=2} en_t;
module t_1(input clk, input [7:0] a, input signed [3:0] s, output logic [7:0] o, output logic [15:0] p);
  // unique case / casez / signed field
  st_t x; assign x = a; always_comb begin o = x.lo; p = x.lo * s; end
endmodule
module t_2(input clk, input [7:0] a, b, output [8:0] o, output [7:0] p, output [15:0] q, output [7:0] r);
  assign o = {a + b}; assign p = (a + b) >> 1; assign q = {8'h0, a} << b[2:0]; assign r = (a - b) >>> 1;
endmodule
module t_3(input clk, input signed [7:0] a, input [7:0] b, output signed [15:0] o, output [15:0] p, output [15:0] q, output [15:0] r);
  assign o = a >>> b[2:0]; assign p = b[7] ? a : b; assign q = b[7] ? a : 8'sd3; assign r = $signed(b) >>> 2 | a;
endmodule
module t_4(input clk, input [7:0] a, output logic [3:0] o, output logic [3:0] p);
  always_comb casez (a) 8'b1???????: o = 1; 8'b01??????: o = 2; 8'b0?1?????: o = 3; default: o = 0; endcase
  always_comb casex (a[3:0]) 4'b1x0x: p = 1; 4'bxx11: p = 2; default: p = 0; endcase
endmodule
module t_5(input clk, input [3:0] a, input [3:0] d, output logic [3:0] o, output logic [7:0] c);
  function automatic [3:0] f(input [3:0] x, input [3:0] n = 3); f = 0; for (int i = 0; i < 4; i++) if (i < n) f[i] = x[3-i]; endfunction
  always_ff @(posedge clk) begin o <= f(a); c <= c + f(d, a); end
endmodule
module t_6(input clk, input [3:0] a, input en, output [3:0] o, output [2:0] cnt);
  reg [3:0] m [0:7]; reg [2:0] w = 0, r = 0;
  always @(posedge clk) if (en) begin m[w] <= a; w <= w + 1; end
  always @(posedge clk) if (w != r && !en) r <= r + 1;
  assign o = m[r]; assign cnt = w - r;
endmodule
module t_7(input clk, input [7:0] a, input [2:0] i, output logic [7:0] o, output logic [7:0] o2);
  always_comb begin o = a; o[i -: 2] = 2'b10; o2 = '0; o2[i +: 3] = a[2:0]; end
endmodule
module t_8(input clk, input [2:0] a, output logic [7:0] y, output logic [31:0] z);
  localparam logic [7:0] T [8] = '{1,2,3,5,8,13,21,34}; assign y = T[a]; assign z = 32'(signed'(T[a]) ) + $clog2(a+1);
endmodule
module t_9(input clk, input signed [7:0] a, b, output o1, o2, o3, output signed [7:0] m, n);
  assign o1 = a < b; assign o2 = a < $unsigned(b); assign o3 = a[7:0] < b; assign m = a / (b | 8'sd1); assign n = a % (b | 8'sd1);
endmodule
