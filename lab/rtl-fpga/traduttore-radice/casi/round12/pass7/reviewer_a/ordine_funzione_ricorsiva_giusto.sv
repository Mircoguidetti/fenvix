module t(input clk, input [7:0] a, b, output logic [7:0] y0, y1, z);   // g read before the call, as it is written
 logic [7:0] g; 
 always_ff @(posedge clk) begin g <= a + b + b; y1 <= (a ^ 8'h0f) + (b ^ 8'h55); y0 <= b; end
 assign z = g;
endmodule
