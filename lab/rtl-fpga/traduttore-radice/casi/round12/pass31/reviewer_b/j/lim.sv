// a transfer must not go past the end of a window; the end is a register
module lim(input clk, input rst, input v, input [31:0] adr, input [31:0] len, input [31:0] top, output logic err, output logic [7:0] n);
 always_ff @(posedge clk) if(rst) begin err<=0; n<=0; end else if(v) begin err <= adr + len > top; if(adr + len > top) n<=n+8'd1; end
endmodule
