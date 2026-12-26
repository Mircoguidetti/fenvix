// v6
module t(input clk, input [3:0] a, output logic [7:0] g); logic [4:0] r; logic [3:0] s = 0; always_ff @(posedge clk) s <= s + a; always_comb case (s) 4'd0: r = 5'h11; 4'd1: r = 2; 4'd2: r = 3; 4'd3: r = 1; 4'd4: r = 0; 4'd5: r = 9; 4'd6: r = 20; 4'd7: r = 8; 4'd8: r = 6; 4'd9: r = 30; 4'd10: r = 13; 4'd11: r = 27; default: r = 31; endcase always @(posedge (clk | r[4])) g <= g + 1; endmodule
