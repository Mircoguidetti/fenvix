module s1(input clk, input [7:0] a, output logic [7:0] y, output logic [31:0] n);
  logic [7:0] r [4]; integer i;
  always_ff @(posedge clk) begin
    i = 0;
    while (i < 40) begin r[i[1:0]] <= r[i[1:0]] + a; i = i + 1; end
    y <= r[1];
  end
  assign n = 0;
  always_ff @(posedge clk) if ((a / a) != 8'd1) $fatal(1, "no");
endmodule
