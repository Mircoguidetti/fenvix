// an array behind a wide address, cleared by an asynchronous reset: circt-verilog forgets that reset (gstack/07, CRITICAL)
module lost_reset(input clk, input rst_n, input we, input [31:0] addr, input [7:0] wd, output [7:0] rd, output reg [7:0] n);
  reg [7:0] cfg [0:3];
  wire hit = addr[31:4] == 28'h4000_000;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cfg[0] <= 0; cfg[1] <= 0; cfg[2] <= 0; cfg[3] <= 0; end
    else if (we && hit) cfg[addr[3:2]] <= wd;
  always @(posedge clk or negedge rst_n) if (!rst_n) n <= 0; else n <= n + 1;
  assign rd = cfg[addr[3:2]];
endmodule
