module j4(input clk, input [7:0] a, input e, input [1:0] i, output logic [7:0] y, output logic [7:0] z);
  // = in pieces, one of the writers starts on the divided clock made by the other
  logic [7:0] t; 
  always @(posedge clk) begin t[3:0] = t[3:0] + 1; if (e) t[{1'b0,i}] = a[0]; end
  always @(posedge t[1]) begin t[7:4] = t[7:4] ^ a[3:0]; end
  always @(posedge clk) y <= {t[3:0], t[7:4]};
  assign z = t;
endmodule
