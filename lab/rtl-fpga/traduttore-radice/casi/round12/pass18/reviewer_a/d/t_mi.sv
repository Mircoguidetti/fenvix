module sx(input [7:0] x [3:0], output [7:0] y [3:0]); genvar i; for (i=0;i<4;i++) assign y[i] = x[i] + i; endmodule
module sb(input a, input [1:0] b, output c); assign c = a ^ b[1]; endmodule
interface bi #(parameter W=8)(input clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); function automatic logic hs(); return v & r; endfunction endinterface
module t_mi(input clk, input [2:0] i, input [7:0] a, input w, output logic ok);
  logic [7:0] m [4:7]; logic [7:0] r0, r1, r2, r3; always_ff @(posedge clk) if (w) m[4 + i[1:0]] <= a; always_ff @(posedge clk) if (w) case (i[1:0]) 0: r0 <= a; 1: r1 <= a; 2: r2 <= a; 3: r3 <= a; endcase
  assign ok = m[4] == r0 && m[5] == r1 && m[6] == r2 && m[7] == r3;
endmodule
