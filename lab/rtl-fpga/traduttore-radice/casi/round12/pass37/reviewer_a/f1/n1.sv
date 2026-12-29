module n1(input logic clk, input logic [1:0] m, input logic [7:0] a, b, output logic [7:0] y, z, output logic [7:0] q);
 // lettura di un filo fra due scritture
 logic [7:0] x, u; wire [7:0] w = x + 8'd1; wire [7:0] v = u ^ 8'h3;
 always_comb begin x=a; if (m[0]) begin y=w; x=b; end else y='0; end
 always_comb begin if (m[1]) begin u=a; end else begin u=b; end z=v; end
 always_ff @(posedge clk) q<=y^z;
endmodule
