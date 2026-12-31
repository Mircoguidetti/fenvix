module q11(input logic clk, input logic [7:0] d, input logic [1:0] m, output logic [7:0] y);
  always @(posedge clk) begin case (m) 2'b00: y[3:0] <= d[7:4]; 2'b01: y[7:4] <= d[3:0]; 2'b10: {y[0], y[7:1]} <= y; default: ; endcase end
endmodule
