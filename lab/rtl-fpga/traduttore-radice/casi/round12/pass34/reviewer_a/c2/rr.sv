module t #(parameter N=5)(input clk, rst, input [N-1:0] req, input en, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] id, output any);
 logic [N-1:0] mask; wire [N-1:0] mreq = req & mask; wire [N-1:0] sel = |mreq ? mreq : req;
 always_comb begin gnt = '0; id = '0; for (int i = N-1; i >= 0; i--) if (sel[i]) begin gnt = '0; gnt[i] = 1'b1; id = i[$clog2(N)-1:0]; end end
 assign any = |req;
 always_ff @(posedge clk) if (rst) mask <= '1; else if (en && any) mask <= ~((gnt << 1) - 1'b1);
endmodule
