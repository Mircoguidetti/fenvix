// revisore esterno giro 7: `<=` e `=` sulla stessa variabile nello stesso blocco con fronte
module q(input clk, input a, output y_o, output r_o);
  reg [1:0] r = 2'd0;
  reg y = 1'b0, z = 1'b0;
  always @(posedge clk) begin r <= {r[0], a}; r = r + 2'd1; y <= r[0]; z <= r[1]; end
  assign y_o = y; assign r_o = z;
endmodule
