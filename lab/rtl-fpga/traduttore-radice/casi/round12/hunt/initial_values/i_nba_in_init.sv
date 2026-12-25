module i_nba_in_init(input clk, input d, output logic [3:0] a, b); initial begin a <= 4'd5; b = 4'd2; end always_ff @(posedge clk) begin a <= a + d; b <= a; end endmodule
