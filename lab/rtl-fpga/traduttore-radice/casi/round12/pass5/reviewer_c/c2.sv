module c2(input clk, input [3:0] d, output logic [3:0] total, output logic [3:0] o);
  wire [3:0] plus1 = total + 4'd1;
  always @(posedge clk) begin for (int i = 0; i < 2; i++) begin o <= plus1; total = d + i[3:0]; end end
endmodule
