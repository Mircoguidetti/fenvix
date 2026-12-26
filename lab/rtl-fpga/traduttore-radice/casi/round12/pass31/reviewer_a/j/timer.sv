module timer(input clk, rst, input wr, input [3:0] a, input [31:0] wd, output logic irq, pwm, output logic [31:0] rd);
  logic [31:0] cnt, per, cmp, pre, pc; logic en;
  wire tick = pc >= pre; wire wrap = cnt >= per;
  always_ff @(posedge clk) if (rst) begin cnt <= 0; per <= 0; cmp <= 0; pre <= 0; pc <= 0; en <= 0; irq <= 0; pwm <= 0; end else begin
    if (en) begin pc <= tick ? 0 : pc + 1; if (tick) cnt <= wrap ? 0 : cnt + 1; irq <= irq | (tick & wrap); pwm <= cnt < cmp; end
    if (wr) case (a) 0: en <= wd[0]; 4: per <= wd; 8: cmp <= wd; 12: pre <= wd; 1: irq <= 0; default:; endcase end
  always_comb case (a) 0: rd = {30'b0, irq, en}; 4: rd = per; 8: rd = cmp; 12: rd = cnt; default: rd = 0; endcase
endmodule
