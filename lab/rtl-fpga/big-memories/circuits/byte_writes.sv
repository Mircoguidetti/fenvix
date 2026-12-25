// about: 40,960 x 32 bits written one byte at a time
// memory: mem 32 40960 image
module byte_writes(input clk, input [3:0] be, input [15:0] a0, input [31:0] d, output [31:0] q);
  reg [31:0] mem [0:40959]; reg [15:0] pc = 16'd32768;
  initial $readmemh("mem.hex", mem);
  always @(posedge clk) begin
    pc <= a0;
    if (be[0]) mem[a0][7:0] <= d[7:0];
    if (be[1]) mem[a0][15:8] <= d[15:8];
    if (be[2]) mem[a0][23:16] <= d[23:16];
    if (be[3]) mem[a0][31:24] <= d[31:24];
  end
  assign q = mem[pc];
endmodule
