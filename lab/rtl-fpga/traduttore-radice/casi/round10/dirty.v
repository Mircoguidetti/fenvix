// a write of 4 bits at the constant position 37 of a register of 40 bits (one is past the end): Verilator leaves bit 40 dirty, and `q != 0` sees it
module dirty(input clk, input rst_n, input ld, input [3:0] d, output reg [39:0] q, output busy, output reg [7:0] n);
  wire [5:0] at = 6'd37;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) q <= 0;
    else if (ld) q[at +: 4] <= d;
  assign busy = q != 0;
  always @(posedge clk or negedge rst_n) if (!rst_n) n <= 0; else if (busy) n <= n + 1;
endmodule
