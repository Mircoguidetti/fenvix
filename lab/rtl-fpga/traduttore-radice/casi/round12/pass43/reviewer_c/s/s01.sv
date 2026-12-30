module s01(input clk, input [3:0] s, input [7:0] d[4], output logic [7:0] q[4], output logic [31:0] f);
 always_ff @(posedge clk) begin q <= d; if (s[0]) q[1:2] <= d[2:3]; f <= {d[0],d[1],d[2],d[3]}; end endmodule
