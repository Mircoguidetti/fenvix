module icg_cell(input clk, en, te, output gclk); reg l; always @(clk or en or te) if(!clk) l<=en|te; assign gclk=clk&l; endmodule
module icg2(input clk, input en, te, input [7:0] d, output logic [7:0] q); wire g; icg_cell u(.clk, .en, .te, .gclk(g)); always_ff @(posedge g) q<=d; endmodule
