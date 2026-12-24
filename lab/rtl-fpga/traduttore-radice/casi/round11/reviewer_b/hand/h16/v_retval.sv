//C clk=2
module v_retval(input clk, input [3:0] a, input b, output reg [3:0] q, output reg [3:0] c); function automatic logic f(input [3:0] x, output logic [3:0] y); y = x + 1; return x[0]; endfunction logic [3:0] t; always @(posedge clk) begin t = 0; if (b && f(a, t)) q <= t; else q <= 0; c <= t; end endmodule
