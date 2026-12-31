module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 sub u(.clk, .d, .q); assign r = u.cnt; endmodule module sub(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] cnt; always_ff @(posedge clk) begin cnt <= cnt+1; q <= d; end
endmodule
