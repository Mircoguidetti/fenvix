// SPI slave: MISO is 0 while busy, the data when selected, released when not selected
module spi(input clk, input cs_n, input busy, input [7:0] d, input load, output reg miso);
  reg [7:0] sh;
  always @(posedge clk) if (load) sh <= d; else sh <= {sh[6:0], 1'b0};
  always @(*)
    if (busy) miso = 1'b0;
    else if (!cs_n) miso = sh[7];
    else miso = 1'bz;
endmodule
