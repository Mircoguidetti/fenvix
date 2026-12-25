// SPI slave: miso is released when the chip is not selected
module spis(input clk, input cs_n, input load, input [7:0] tx, output miso, output reg [2:0] bitn);
  reg [7:0] sh = 0; initial bitn = 0;
  assign miso = cs_n ? 1'bz : sh[7];
  always @(posedge clk) if (load) begin sh <= tx; bitn <= 0; end else if (!cs_n) begin sh <= {sh[6:0], 1'b0}; bitn <= bitn + 1; end
endmodule
