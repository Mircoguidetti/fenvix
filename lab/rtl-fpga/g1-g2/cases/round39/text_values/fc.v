// an `ifdef with only a comment that Verilator reads: with it, a value without a branch is an error while running
module fc(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 0;
  always @(posedge clk)
    case (d[1:0])
`ifdef FULL
// synopsys full_case
`endif
      2'd3: q <= d;
      2'd2: q <= 8'd1;
    endcase
endmodule
