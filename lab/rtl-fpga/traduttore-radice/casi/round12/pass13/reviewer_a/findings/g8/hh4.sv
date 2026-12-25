module hh4(input clk, en, input [7:0] a, output logic [7:0] y, z); logic [7:0] m [0:1]; integer i; initial for (i=0;i<2;i=i+1) m[i] <= i + 1;
 always_ff @(posedge clk) begin m[en] <= a; z <= m[1]; end assign y = m[0]; endmodule
