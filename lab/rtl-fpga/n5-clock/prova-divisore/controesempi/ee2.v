// Revisore esterno del codice, giro 6 (file e2.v del revisore): assegnamento usato come espressione in always @*
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] c = 2'd0;
  reg [1:0] w, t;
  always @* begin t = c; w = t + (t += 2'd1); end
  always @(posedge clk) begin c <= c + {1'b0, a}; y <= w[0]; z <= w[1]; end
  assign y_o = y; assign r_o = z;
endmodule
