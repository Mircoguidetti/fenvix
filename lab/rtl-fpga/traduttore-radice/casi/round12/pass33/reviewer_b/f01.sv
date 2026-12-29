// I2C-like slave with clock taken from a line, start/stop detection on data edges
module t(input scl, sda, rst_n, input [6:0] me, output reg sda_o, output reg [7:0] rx, output reg got, output reg [3:0] n, output reg [1:0] st);
  reg start, stop; wire res_start = !rst_n | (start & n != 0); wire res_stop = !rst_n | (st == 0);
  always @(negedge sda or posedge res_start) if (res_start) start <= 0; else start <= scl; always @(posedge sda or posedge res_stop) if (res_stop) stop <= 0; else stop <= scl;
  reg [7:0] sh; always @(posedge scl or negedge rst_n) if (!rst_n) begin sh <= 0; n <= 0; st <= 0; got <= 0; end else if (start && n == 0 && st != 1) begin st <= 1; n <= 1; sh <= {sh[6:0], sda}; end else if (stop) begin st <= 0; n <= 0; end else if (st != 0) begin if (n == 9) begin n <= 0; if (st == 1) st <= sh[7:1] == me ? 2 : 3; else rx <= sh; end else begin n <= n + 1; if (n < 8) sh <= {sh[6:0], sda}; end got <= n == 8 && st == 2; end
  always @(negedge scl or negedge rst_n) if (!rst_n) sda_o <= 1; else sda_o <= !(n == 9 && (st == 2 || st == 1 && sh[7:1] == me));
endmodule
