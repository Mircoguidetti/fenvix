module b1(input [31:0] x, output [7:0] y, output [31:0] z); // division
 function automatic [7:0] r(input int k); return 8'(200 / k); endfunction
 assign y = r(3) ^ x[7:0]; if (r(0) == 0) assign z = x; else assign z = ~x; endmodule
module b2(input [31:0] x, input [1:0] s, output [7:0] y, output [31:0] z); // table in a packed constant, index from a loop in the circuit
 localparam logic [3:0][7:0] T = 32'h44332211; function automatic [7:0] tab(input int k); return T[k]; endfunction
 wire [7:0] w [4]; for (genvar i = 0; i < 4; i++) assign w[i] = tab(i) & x[7:0]; assign y = w[s];
 if (tab(4) == 8'h11) assign z = x; else assign z = ~x; endmodule
module b3(input [31:0] x, output [7:0] y, output [31:0] z); // writing past the end in a constant function
 function automatic [7:0] m(input int k); m = 8'h0; m[k] = 1; endfunction
 assign y = m(3) ^ x[7:0]; if (m(8) == 1) assign z = x; else assign z = ~x; endmodule
module b4(input [31:0] x, output [7:0] y, output [31:0] z); // one bit
 function automatic logic b(input [7:0] v, input int k); return v[k]; endfunction
 assign y = {8{b(x[7:0], 7)}}; localparam logic P = b(8'h01, 8) ? 1'b1 : 1'b0; assign z = P ? x : ~x; endmodule
module b5(input [31:0] x, output [7:0] y, output [31:0] z); // below 0
 function automatic [7:0] f(input [31:0] v, input int k); return v[(k-1)*8 +: 8]; endfunction
 assign y = f(x, 1); if (f(32'h12345678, 0) == 8'h12) assign z = x; else assign z = ~x; endmodule
module b6(input clk, input [31:0] x, output logic [7:0] y, output [31:0] z); // width of a parameter
 function automatic [2:0] f(input [7:0] v, input int k); return v[k*2 +: 2]; endfunction
 always_ff @(posedge clk) y <= f(x[7:0], 2); logic [(f(8'b11100101, 4) == 1 ? 7 : 3):0] w; assign w = x[7:0]; assign z = w; endmodule
