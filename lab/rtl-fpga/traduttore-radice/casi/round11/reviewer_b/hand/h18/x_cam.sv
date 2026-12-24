//C clk=2
module x_cam(input clk, input rst, input we, input [7:0] wa, input [31:0] k, output reg hit, output reg [7:0] ix); reg [31:0] t [0:255]; reg [255:0] v; integer i; always @(posedge clk) if (rst) v <= 0; else if (we) begin t[wa] <= k; v[wa] <= 1; end always @* begin hit = 0; ix = 0; for (i = 0; i < 256; i = i + 1) if (v[i] && t[i] == k) begin hit = 1; ix = i; end end endmodule
