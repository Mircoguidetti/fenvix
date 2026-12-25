module bb6(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 localparam D = 8; reg [$clog2(D):0] wp=0, rp=0; logic [31:0] m [0:D-1];
 always_ff @(posedge clk) begin if (a[0]) begin m[wp] <= d; wp <= (wp == D-1) ? 0 : wp + 1; end  y <= m[rp]; if (a[1]) rp <= rp == D-1 ? 0 : rp + 1; end
endmodule
