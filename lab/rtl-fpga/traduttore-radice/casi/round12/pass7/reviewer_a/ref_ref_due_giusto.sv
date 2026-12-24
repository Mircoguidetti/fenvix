module t(input clk, input [7:0] a, output logic [7:0] y, z);
 logic [7:0] v;
 always_ff @(posedge clk) begin v = a; for (int i = 0; i < 3; i++) begin v = v + 8'd3; v = v ^ 8'h55; end y <= v; end
 assign z = v;
endmodule
