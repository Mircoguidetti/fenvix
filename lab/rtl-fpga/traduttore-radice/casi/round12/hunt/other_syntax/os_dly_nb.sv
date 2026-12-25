module os_dly_nb(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q <= #1 a; r <= #1 q + 1; end endmodule
