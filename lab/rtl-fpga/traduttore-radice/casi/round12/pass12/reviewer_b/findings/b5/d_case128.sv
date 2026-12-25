//T d_case128
module d_case128(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire [127:0] w={8{a,b}}; always_comb case (w) 128'h0: y=1; {8{16'h1234}}: y=2; {8{16'hffff}}: y=3; default: y=4; endcase assign z=0;
endmodule
