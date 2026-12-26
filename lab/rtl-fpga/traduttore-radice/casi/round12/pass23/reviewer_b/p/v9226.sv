module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; wire [7:0] al=q; function automatic logic [7:0] f(); return al; endfunction logic [7:0] o1; always_ff @(posedge clk) begin o1<=f(); q<=a; end assign y=o1; logic [7:0] p,p2; always_ff @(posedge clk) begin p2<=p; p<=a; end assign r=p2;

endmodule
