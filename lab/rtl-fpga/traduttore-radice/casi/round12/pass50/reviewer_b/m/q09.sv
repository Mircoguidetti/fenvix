module q09(input logic clk, input logic [31:0] a, output logic [31:0] y, z);
  always_ff @(posedge clk) begin y <= {<<8{a}}; {>>{z[7:0], z[31:8]}} <= a; end
endmodule
