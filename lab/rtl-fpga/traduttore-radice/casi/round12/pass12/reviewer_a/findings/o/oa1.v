module oa1(clk, rst, wr, rd, din, dout, cnt, ovf);
 input clk, rst, wr, rd; input [7:0] din; output [7:0] dout; output [4:0] cnt; output ovf; reg [4:0] cnt; reg ovf; reg [7:0] mem [0:15]; reg [3:0] wp, rp; integer i; reg [7:0] tmp;
 function [3:0] inc; input [3:0] p; begin inc = p + 1'b1; end endfunction
 task do_reset; begin cnt <= 0; wp <= 0; rp <= 0; ovf <= 1'b0; for (i = 0; i < 16; i = i + 1) mem[i] <= 8'h00; end endtask
 always @(posedge clk or posedge rst) if (rst) do_reset; else begin tmp = din ^ 8'hA5; case ({wr, rd}) 2'b10: if (cnt < 16) begin mem[wp] <= tmp; wp <= inc(wp); cnt <= cnt + 1; end else ovf <= 1; 2'b01: if (cnt != 0) begin rp <= inc(rp); cnt <= cnt - 1; end 2'b11: begin mem[wp] <= tmp; wp <= inc(wp); rp <= inc(rp); end endcase end
 assign dout = mem[rp];
endmodule
