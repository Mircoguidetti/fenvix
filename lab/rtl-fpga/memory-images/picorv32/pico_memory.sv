// PicoRV32 with its memory inside: 64 KiB, filled with $readmemh, read without a register between the memory and the processor.
// The processor is the original file, not changed. A byte written at 0x10000000 is a character, a word written at 0x10000004 ends the program.
module pico_memory #(parameter FILE = "firmware.hex") (
  input clk, input resetn, output trap, output valid, output [31:0] address, output [31:0] written, output [3:0] strobe, output [31:0] word,
  output reg [31:0] result, output reg done
);
  reg [31:0] memory [0:16383];
  initial $readmemh(FILE, memory);
  assign word = memory[address[15:2]];
  wire in_memory = address[31:16] == 16'd0;
  picorv32 cpu (
    .clk(clk), .resetn(resetn), .trap(trap), .mem_valid(valid), .mem_ready(valid), .mem_addr(address), .mem_wdata(written), .mem_wstrb(strobe),
    .mem_rdata(valid && in_memory ? word : 32'd0), .pcpi_wr(1'b0), .pcpi_rd(32'd0), .pcpi_wait(1'b0), .pcpi_ready(1'b0), .irq(32'd0)
  );
  integer i;
  always @(posedge clk) begin
    if (!resetn) begin done <= 1'b0; result <= 32'd0; end
    else if (valid && |strobe) begin
      if (in_memory) begin for (i = 0; i < 4; i = i + 1) if (strobe[i]) memory[address[15:2]][8*i +: 8] <= written[8*i +: 8]; end
      else if (address == 32'h1000_0004) begin result <= written; done <= 1'b1; end
    end
  end
endmodule
