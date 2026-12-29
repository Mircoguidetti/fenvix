module icg(input logic clk, en, output logic g); logic l; always_latch if (~clk) l <= en; assign g = clk & l; endmodule
module cell_ #(parameter int W=8) (input logic ck, rn, input logic [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge ck or negedge rn) if (!rn) q<='0; else q<=d; endmodule
module gclka (input logic clk, rst_n, input logic [3:0] en, input logic [3:0][7:0] d, output logic [3:0][7:0] q); wire [3:0] g; icg u[3:0] (.clk(clk), .en(en), .g(g)); cell_ c[3:0] (.ck(g), .rn(rst_n), .d(d), .q(q)); endmodule
