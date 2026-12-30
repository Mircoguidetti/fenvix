module r11(input logic clk, rst, input logic [3:0] rq, output logic [3:0] gn); logic [3:0] mk, un, ms; always_comb begin ms = rq & mk; un = |ms ? ms : rq; gn = un & -un; end always_ff @(posedge clk) if (rst) mk <= '1; else if (|gn) begin mk <= '1; for (int i=0;i<4;i++) if (gn[i]) for (int j=0;j<=i;j++) mk[j] <= 1'b0; end
endmodule
