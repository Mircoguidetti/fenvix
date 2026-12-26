module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q=8'h11; logic [7:0] z=q+1; logic [7:0] g; initial begin g=z; if (g==8'h12) g=g<<1; else g=0; end always_ff @(posedge clk) begin q<=a; z<=q; g<=g+z; end assign y={q,z,g}; logic [7:0] q1=8'h11,z1=8'h12,g1=8'h24; always_ff @(posedge clk) begin q1<=a; z1<=q1; g1<=g1+z1; end assign r={q1,z1,g1};

endmodule
