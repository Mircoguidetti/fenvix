module bytewrite_tdp #(parameter NUM_COL=4, COL_WIDTH=8, ADDR_WIDTH=3, DATA_WIDTH=NUM_COL*COL_WIDTH)(input clkA, input enaA, input [NUM_COL-1:0] weA, input [ADDR_WIDTH-1:0] addrA, input [DATA_WIDTH-1:0] dinA, output reg [DATA_WIDTH-1:0] doutA,
  input clkB, input enaB, input [NUM_COL-1:0] weB, input [ADDR_WIDTH-1:0] addrB, input [DATA_WIDTH-1:0] dinB, output reg [DATA_WIDTH-1:0] doutB);
  reg [DATA_WIDTH-1:0] ram_block [(2**ADDR_WIDTH)-1:0]; integer i;
  always @(posedge clkA) if (enaA) begin for (i=0;i<NUM_COL;i=i+1) if (weA[i]) ram_block[addrA][i*COL_WIDTH +: COL_WIDTH] <= dinA[i*COL_WIDTH +: COL_WIDTH]; doutA <= ram_block[addrA]; end
  integer j;
  always @(posedge clkB) if (enaB) begin for (j=0;j<NUM_COL;j=j+1) if (weB[j]) ram_block[addrB][j*COL_WIDTH +: COL_WIDTH] <= dinB[j*COL_WIDTH +: COL_WIDTH]; doutB <= ram_block[addrB]; end
endmodule
