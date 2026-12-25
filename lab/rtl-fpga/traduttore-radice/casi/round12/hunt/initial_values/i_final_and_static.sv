module i_final_and_static(input clk, input d, output logic [7:0] q); always_ff @(posedge clk) begin static logic [7:0] n = 8'd100; n = n + d; q <= n; end final $display("%d", q); endmodule
