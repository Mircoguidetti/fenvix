module t #(parameter D=6, W=9)(input clk, rst_n, push, pop, input [W-1:0] din, output [W-1:0] dout, output full, empty, output logic [$clog2(D+1)-1:0] cnt, output logic ovf);
 logic [W-1:0] mem [D]; logic [$clog2(D)-1:0] wp, rp;
 function automatic logic [$clog2(D)-1:0] inc(input logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
 assign full = cnt == D, empty = cnt == 0, dout = mem[rp];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= '0; rp <= '0; cnt <= '0; ovf <= 0; end else begin
  if (push && !full) begin mem[wp] <= din; wp <= inc(wp); end
  if (pop && !empty) rp <= inc(rp);
  cnt <= cnt + (push && !full) - (pop && !empty); ovf <= ovf | (push & full); end
endmodule
