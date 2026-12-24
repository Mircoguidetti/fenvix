module q3(input clk, input [7:0] a, input s, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t;
  always @(posedge clk) begin
    t[3:0] = a[3:0]; z <= t; if (s) t[7:4] = a[7:4]; y <= t;
  end
endmodule
