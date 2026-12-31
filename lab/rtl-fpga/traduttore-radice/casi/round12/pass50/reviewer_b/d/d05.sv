// SPI master + slave in the other clock, clock divider by registers
module d05(input clk, input rst_n, input go, input [7:0] tx, output reg [7:0] rx, output reg busy, output [7:0] srx, output reg sdone, input [7:0] stx);
  reg sck, cs_n, mosi; reg [2:0] div, n; reg [7:0] sh; wire miso;
  always @(posedge clk or negedge rst_n) if (~rst_n) begin sck <= 0; cs_n <= 1; busy <= 0; div <= 0; n <= 0; sh <= 0; mosi <= 0; rx <= 0; end
    else if (!busy) begin if (go) begin busy <= 1; cs_n <= 0; sh <= tx; mosi <= tx[7]; div <= 0; n <= 0; end end
    else begin div <= div + 1; if (div == 3) begin sck <= 1; sh <= {sh[6:0], miso}; end if (div == 7) begin sck <= 0; mosi <= sh[7]; n <= n + 1; if (n == 7) begin busy <= 0; cs_n <= 1; rx <= sh; end end end
  reg [7:0] s, so; reg [2:0] c; assign srx = s; assign miso = cs_n ? 1'b0 : so[7];
  always @(posedge sck or posedge cs_n) if (cs_n) c <= 0; else begin c <= c + 1'b1; s <= {s[6:0], mosi}; end
  always @(negedge sck or posedge cs_n) if (cs_n) so <= stx; else so <= {so[6:0], 1'b0};
  reg [2:0] sy; always @(posedge clk or negedge rst_n) if (!rst_n) begin sy <= 3'b111; sdone <= 0; end else begin sy <= {sy[1:0], cs_n}; sdone <= sy[1] & ~sy[2]; end
endmodule
