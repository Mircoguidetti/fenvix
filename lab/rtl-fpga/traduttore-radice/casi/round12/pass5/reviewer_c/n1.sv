module n1(input clk, input [3:0] d, output logic o, output [31:0] version);
  logic [3:0] total;
  wire [3:0] next_total_a = total + 4'd1, next_total_b = 4'd1 + total;
  assign version = 32'h0102_0003;
  always @(posedge clk) begin
    total = d;
    o <= next_total_a[0] ^ next_total_b[0];
  end
endmodule
