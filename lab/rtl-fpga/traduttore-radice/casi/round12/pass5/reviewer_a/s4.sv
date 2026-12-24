module s4(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] w);
  integer i;   // shift register: with the normal Verilator every bit takes d[0] at once
  always @(posedge clk) begin
    i = 1; w <= d;
    while (i < 8) begin q[i] <= q[i-1]; i = i + 1; end
    q[0] <= d[0];
  end
endmodule
