module c1(input clk, input [3:0] d, output logic [3:0] o);
  logic [3:0] mem [0:3]; wire [3:0] rd = mem[0] + 4'd1;
  always @(posedge clk) begin mem[0] = d; o <= rd; end
endmodule
