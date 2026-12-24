`define W 16
`define INC 1
`define INIT 0
`define STEP 2
`define MASK 16'hffff
`define ROUND 0
`define SIGN 0
`define MODE 1
`define PICK \bus[0]
`ifdef FPGA
  `ifdef XILINX
    `ifndef ASIC
      `ifndef GOWIN
        `undef PICK
        `define PICK \bus[1]
      `endif
    `endif
  `endif
`endif
module o1(input wire clk, output reg [`W-1:0] q);
  wire [15:0] \bus[0] = 16'd1;
  wire [15:0] \bus[1] = 16'd9;
  initial q = `INIT;
  always @(posedge clk) q <= (q + `INC + `STEP + `PICK + `ROUND + `SIGN + `MODE) & `MASK;
endmodule
