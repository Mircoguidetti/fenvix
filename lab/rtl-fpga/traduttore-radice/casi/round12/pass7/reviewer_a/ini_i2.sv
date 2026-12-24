module t(input clk, input [7:0] a, output logic [7:0] y, z, w);
 logic [7:0] m [2]; initial m = '{8'h11, 8'h22};
 always_comb begin m[0] = 8'h00; m[1] = a; end
 assign y = m[0]; assign z = m[1];
 logic [7:0] n [2]; initial n[1] = 8'h33; always_comb n[1] = 8'h7; always_ff @(posedge clk) w <= w + n[1];
endmodule
