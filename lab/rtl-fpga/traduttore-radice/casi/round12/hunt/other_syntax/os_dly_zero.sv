module os_dly_zero(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) begin q = a; r <= #0 q; end endmodule
