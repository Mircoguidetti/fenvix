module d5s #(int K = 1)(input logic clk, input logic [95:0] a, output logic [7:0] y); logic [95:0] r, s;  function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8+4 +: 8]; endfunction 
 always_ff @(posedge clk) begin r <= a; s <= ~r; end assign y = lane(r, K) ^ s[7:0]; endmodule
module d5(input logic clk, input logic [95:0] a, output logic [7:0] y, z); d5s #(1) u(clk, a, z); d5s #(11) v(clk, a, y); endmodule
module d6(input logic clk, input logic [95:0] a, output logic [7:0] y); d5s #(11) v(clk, a, y); endmodule
module d7(input logic [95:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8+4 +: 8]; endfunction 
 assign y = lane(a, 11); endmodule
module d8(input logic [95:0] a, output logic [7:0] y [12]); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8+4 +: 8]; endfunction 
 always_comb for (int i = 0; i < 12; i++) y[i] = lane(a, i); endmodule
module d9(input logic [95:0] a, output logic [7:0] y [12]); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8+4 +: 8]; endfunction 
 for (genvar i = 0; i < 12; i++) assign y[i] = lane(a, i); endmodule
module d10(input logic [30:0] a, output logic [7:0] y [4]); function automatic logic [7:0] lane(input logic [30:0] x, input int k); return x[k*8 +: 8]; endfunction 
 for (genvar i = 0; i < 4; i++) assign y[i] = lane(~a, i); endmodule
module d11(input logic [30:0] a, output logic [7:0] y ); function automatic logic [7:0] lane(input logic [30:0] x, input int k); return x[k*8 +: 8]; endfunction 
 assign y = lane(~a, 3); endmodule
