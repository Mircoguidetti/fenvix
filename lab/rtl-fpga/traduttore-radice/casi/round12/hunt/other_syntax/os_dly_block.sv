module os_dly_block(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin #1 q = a; r = q; end endmodule
