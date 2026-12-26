// levels kept in a memory, one for each channel
module thr(input clk, input we, input [3:0] ch, input [3:0] wc, input [23:0] wl, input [23:0] x, output logic over);
 logic [23:0] lv[16]; always_ff @(posedge clk) begin if(we) lv[wc]<=wl; over <= x > lv[ch]; end
endmodule
