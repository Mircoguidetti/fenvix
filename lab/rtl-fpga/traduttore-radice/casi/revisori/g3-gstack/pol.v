module t(input clk, input rst, input start, input [7:0] d, output reg [7:0] q, output reg pronto);
 // stile tinyriscv: rst == 1'b0 e' il reset; un divisore che finisce dopo 16 passi
 reg [4:0] k;
 always @(posedge clk) if (rst == 1'b0) begin k <= 0; q <= 0; pronto <= 0; end
  else if (k == 5'd16) begin q <= DATO; pronto <= 1; k <= 0; end else k <= k + 1;
endmodule
