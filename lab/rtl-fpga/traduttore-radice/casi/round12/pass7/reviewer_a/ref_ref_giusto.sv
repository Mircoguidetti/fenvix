module t(input clk, input [7:0] a, input [2:0] n, output logic [7:0] y, z);
 logic [7:0] tot;                            // by hand: x and tot are the same variable
 always_ff @(posedge clk) begin tot = a; for (int i = 0; i < 7; i++) if (i < n) begin tot = tot + 8'd1; tot = {tot[6:0], tot[7]}; end y <= tot; end
 assign z = tot;
endmodule
