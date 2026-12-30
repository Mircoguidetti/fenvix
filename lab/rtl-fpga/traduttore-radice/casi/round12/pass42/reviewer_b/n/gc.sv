module c4s #(int K = 1)(input logic [95:0] a, output logic [7:0] y); function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8 +: 8]; endfunction assign y = lane(a, K) + 8'd1; endmodule
module c4(input logic [95:0] a, output logic [7:0] y, z); c4s #(1) u(a, z); c4s #(12) v(a, y); endmodule
module c5s #(int K = 1)(input logic clk, input logic [95:0] a, output logic [7:0] y); logic [95:0] r, s;  function automatic logic [7:0] lane(input logic [95:0] x, input int k); return x[k*8 +: 8]; endfunction 
 always_ff @(posedge clk) begin r <= a; s <= ~r; end assign y = lane(r, K) ^ s[7:0]; endmodule
module c5(input logic clk, input logic [95:0] a, output logic [7:0] y, z); c5s #(1) u(clk, a, z); c5s #(12) v(clk, a, y); endmodule
module c6(input logic clk, input logic [95:0] a, output logic [7:0] y); c5s #(12) v(clk, a, y); endmodule
module c7s #(int K = 1)(input logic clk, input logic [95:0] a, output logic [7:0] y); logic [95:0] r, s; 
 always_ff @(posedge clk) begin r <= a; s <= ~r; end assign y = r[K*8+:8] ^ s[7:0]; endmodule
module c7(input logic clk, input logic [95:0] a, output logic [7:0] y, z); c7s #(1) u(clk, a, z); c7s #(12) v(clk, a, y); endmodule
