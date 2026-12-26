//C clk=2@0,ck=4@1 rst
module t_9019(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [7:0] o_ro1q, output [7:0] o_rm2r, output [7:0] o_rm3r, output [7:0] o_rm3q, output [5:0] o_hs4y, output [5:0] o_hs4r);
logic [7:0] ro1T [64]; initial for (int j = 0; j < 64; j++) begin ro1T[j] = 8'(j * 7 + 29); if (j % 3 == 0) ro1T[j] = ~ro1T[j]; else ro1T[j][7 -: 4] = j[3:0] ^ 4'd9; end logic [7:0] ro1q; assign ro1q = ro1T[6'(((c[3:3] - $signed(a)) / 8'sd7))];
logic [7:0] rm2m [0:63];  wire [5:0] rm2a = 6'((((6'sd17 * 28) << c) * (f ? (c * 6'sd30) : ro1q))), rm2b = 6'(((|ro1q) ? ro1q[5:4] : $unsigned((c / 5)))); wire [1:0] rm2be = 2'((1'(a) - a[14:12])); wire [7:0] rm2d = 8'($signed((en ? 8'(ro1q) : {8'(ro1q), en}))); logic [7:0] rm2q, rm2r; always_ff @(posedge clk) begin for (int j = 0; j < 2; j++) if (rm2be[j]) rm2m[rm2a][j*4 +: 4] <= rm2d[j*4 +: 4];  end
logic [5:0] rm2ar; always_ff @(posedge clk) rm2ar <= rm2b; assign rm2r = rm2m[rm2ar];
logic [7:0] rm3m [0:63];  wire [5:0] rm3a = 6'(6'(ro1q)), rm3b = 6'(6'(-($unsigned(c)))); wire [7:0] rm3be = 8'(((en ? (b + c) : c[1:0]) - b)); wire [7:0] rm3d = 212; logic [7:0] rm3q, rm3r; always_ff @(negedge ck) begin if (ro1q[2]) rm3m[rm3a] <= 8'(b); rm3q <= rm3m[rm3a]; end
always_comb begin rm3r = rm3m[rm3b]; if (rm3a == rm3b && (a[13:8] == (f ? $signed(8'd20) : a))) rm3r = rm3d; end
logic [5:0] hs4m [0:31]; logic [4:0] hs4c, hs4p; logic hs4cl = 1, hs4v; logic [5:0] hs4r; wire [5:0] hs4y = hs4m[5'(~((c * 32)))]; always_ff @(posedge clk) if (rst) begin hs4cl <= 1; hs4c <= 0; hs4v <= 0; end else if (hs4cl) begin hs4m[hs4c] <= '0; hs4c <= hs4c + 1'b1; if (&hs4c) hs4cl <= 0; end else begin hs4v <= en; hs4p <= (f ? (5'd28 / 4) : rm2r); hs4r <= hs4m[hs4p]; if (hs4v) if (hs4m[hs4p] != '1) hs4m[hs4p] <= hs4m[hs4p] + 1'b1; end
assign o_ro1q = ro1q;
assign o_rm2r = rm2r;
assign o_rm3r = rm3r;
assign o_rm3q = rm3q;
assign o_hs4y = hs4y;
assign o_hs4r = hs4r;
endmodule
