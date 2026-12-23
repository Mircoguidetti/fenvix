module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  reg [3:0] h;
  always @(posedge clk) begin if (we) h <= a; o <= h;
  // verilator translate_off
    o <= h + 1;
  // verilator translate_on
  end
endmodule
