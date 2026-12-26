//C clk=4@0,ck=4@1 rst
module case_1612000136(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [95:0] o, output [0:0] p); wire rst_n = ~rst;
logic [3:0] dp0, dn0, dm0; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp0 <= 0; else {dp0, dm0} <= (a ^ 8'd41); always_ff @(negedge ck) dn0 <= dm0; wire [3:0] dd0 = ck ? dp0 : dn0;
logic [3:0] ds0; always_ff @(posedge ck) ds0 <= dd0;
wire [7:0] w0_ = {dd0, ds0};
logic s03, s13, r03, r13; wire sl3 = (f & w0_[7]); always_ff @(posedge clk or negedge rst_n) if (!rst_n) r03 <= 0; else r03 <= !sl3 & !s13; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s03 <= 0; else s03 <= r03; always_ff @(posedge ck or negedge rst_n) if (!rst_n) r13 <= 0; else r13 <= sl3 & !s03; always_ff @(negedge ck or negedge rst_n) if (!rst_n) s13 <= 0; else s13 <= r13; wire cx3 = (clk & s03) | (ck & s13); logic [7:0] cq3; always_ff @(posedge cx3 or negedge rst_n) if (!rst_n) cq3 <= 0; else cq3 <= cq3 + 1;
wire [7:0] w3_ = cq3;
assign o = {w3_}; assign p = {1'b0};
endmodule
