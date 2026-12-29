// words of many widths and ranges, a depth that is not a power of 2, outputs that read a memory at once, a memory that only the port `load` fills
module words(input clk, input rst, input we, input load, input [4:0] at, input [99:0] d, output reg [99:0] q, output [6:0] low, output [32:0] mid,
             output [99:0] wide, output reg [15:0] rom);
  logic [99:0] big [0:19]; logic [0:6] up [4:28]; logic [32:0] m33 [7:0]; logic [15:0] code [0:31]; logic one [0:4]; logic [4:0] pc;
  assign low = up[at]; assign mid = m33[pc[2:0]]; assign wide = big[at];
  always_ff @(posedge clk) begin
    if (rst) pc <= 0; else pc <= pc + 5'd1 + {4'd0, one[at[1:0]]};
    if (we && at < 20) big[at] <= d;
    if (we && at < 25) up[at + 4] <= d[6:0];
    if (we) m33[at[2:0]] <= d[40:8];
    if (at < 5 && we) one[at[2:0]] <= d[0];
    if (load) code[at] <= d[31:16];
    q <= rst ? 100'd0 : big[pc]; rom <= rst ? 16'd0 : code[pc];
  end
endmodule
