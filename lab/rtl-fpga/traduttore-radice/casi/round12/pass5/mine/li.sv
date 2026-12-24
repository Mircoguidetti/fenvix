module li(input clk, input d, output logic [7:0] q); integer i;
 always_ff @(posedge clk) begin q[0] <= d; for (i = 1; i < 8; i = i + 1) q[i] <= q[i-1]; end
endmodule
