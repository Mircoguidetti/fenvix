module ab(input clk, input [7:0] d, input [2:0] i, output logic [7:0] q, output logic [7:0] w, output logic v);
logic [7:0] sh; always @(posedge clk) begin sh = {sh[6:0], d[0]}; sh[i] = ~sh[i]; q = sh; end
always_latch if (clk) w <= d; let mx(a, b) = a > b ? a : b; assign v = mx(d[3:0], d[7:4]) == 4'd9;
endmodule
