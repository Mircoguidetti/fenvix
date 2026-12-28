//C clk=4@0,ck=10@3 rst
module case_404650001(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [7:0] o_rm1r, output [7:0] o_rm1q, output [129:0] o_rm2r, output [0:0] o_rm3r, output [0:0] o_rm3q, output [5:0] o_hs4y, output [5:0] o_hs4r);
logic [7:0] rm1m [0:255]; initial for (int j = 0; j < 256; j++) rm1m[j] = 8'(j * 7); wire [7:0] rm1a = 8'((($signed(b) >> c[1:0]) << 1)), rm1b = 8'(11'(b)); wire [0:0] rm1be = 1'(b[7:7]); wire [7:0] rm1d = 8'(11'(b)); logic [7:0] rm1q, rm1r; always_ff @(negedge clk) begin for (int j = 0; j < 1; j++) if (rm1be[j]) rm1m[rm1a][j*8 +: 8] <= rm1d[j*8 +: 8]; rm1q <= rm1m[rm1a]; end
logic rm1le; always_latch if (!ck) rm1r = rm1m[rm1b];
logic [129:0] rm2m [31:0];  wire [4:0] rm2a = 5'($signed(rm1r)), rm2b = 5'(5'(((c >>> c) >> c))); wire [129:0] rm2be = c; wire [129:0] rm2d = $signed(52749); logic [129:0] rm2q, rm2r; always_ff @(negedge ck) begin if (f) rm2m[rm2a] <= (rm2m[rm2a] & ~rm2d) | (130'(a) & rm2d);  end
logic [4:0] rm2ar; always_ff @(posedge clk) rm2ar <= rm2b; assign rm2r = rm2m[rm2ar];
logic [0:0] rm3m [0:255];  wire [7:0] rm3a = 8'(8'((rm2r[14] ? (8'(rm2r) << c[1:0]) : (11'(rm1r) % 5)))), rm3b = 8'(b); wire [0:0] rm3be = (b - b); wire [0:0] rm3d = 1'(1'(rm1r)); logic [0:0] rm3q, rm3r; always_ff @(posedge clk) begin if (({8'((f ? rm2r : 8'sd71)), (|rm2r)} == (~(rm2r) >>> 3))) rm3m[rm3a] <= rm3d; if ((en & !($signed(a) >= ('1 | rm2r)))) rm3m[rm3b] <= rm3m[rm3a] + 1; rm3q <= rm3m[rm3a]; end
logic rm3le; always_latch if (!clk) rm3r = rm3m[rm3b];
logic [5:0] hs4m [0:31]; logic [4:0] hs4c, hs4p; logic hs4cl = 1, hs4v; logic [5:0] hs4r; wire [5:0] hs4y = hs4m[5'((({6'(rm1r), en} | $signed(rm3q)) - rm2r))]; always_ff @(posedge clk) if (rst) begin hs4cl <= 1; hs4c <= 0; hs4v <= 0; end else if (hs4cl) begin hs4m[hs4c] <= '0; hs4c <= hs4c + 1'b1; if (&hs4c) hs4cl <= 0; end else begin hs4v <= (^rm3r); hs4p <= 5'((rm1r & $signed((en ? rm1q : rm3q)))); hs4r <= hs4m[hs4p]; if (hs4v) if (hs4m[hs4p] != '1) hs4m[hs4p] <= hs4m[hs4p] + 1'b1; end
assign o_rm1r = rm1r;
assign o_rm1q = rm1q;
assign o_rm2r = rm2r;
assign o_rm3r = rm3r;
assign o_rm3q = rm3q;
assign o_hs4y = hs4y;
assign o_hs4r = hs4r;
endmodule
