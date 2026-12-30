module n17(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic [7:0] f [$]; always_ff @(posedge clk) begin q <= a inside {[3:9], 20, 8'b1??0_0000} ? 1 : 0; o <= s inside {[-5:5]}; end
endmodule
