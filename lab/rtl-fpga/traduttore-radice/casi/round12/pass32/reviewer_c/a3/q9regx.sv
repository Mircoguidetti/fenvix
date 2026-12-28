module t(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] w; always @(posedge clk) w <= w & 8'h0; always @(w) o = w + 8'd3; endmodule
