module c4(input clk, rst, input [7:0] d, output logic [7:0] q[2]); always_ff @(posedge clk) begin if (rst) q <= '{2{8'h0}}; else begin q[0] <= d; q[1] <= q[0]; end end endmodule
