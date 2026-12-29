module ring_stop #(parameter int ID=0, N=6, W=32) (input logic clk, rst_n, input logic [W+$clog2(N):0] up, output logic [W+$clog2(N):0] dn, input logic iv, output logic ir, input logic [$clog2(N)-1:0] idst, input logic [W-1:0] id, output logic ov, output logic [W-1:0] od);
  localparam int DB=$clog2(N); wire uv=up[W+DB]; wire [DB-1:0] ud=up[W+:DB]; wire mine = uv && ud==ID[DB-1:0]; assign ir = ~uv | mine;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin dn<='0; ov<=0; od<='0; end else begin dn <= (uv&~mine) ? up : {iv, idst, id}; ov<=mine; if (mine) od<=up[W-1:0]; end
endmodule
module ring #(parameter int N=6, W=32) (input logic clk, rst_n, input logic [N-1:0] iv, output logic [N-1:0] ir, input logic [N-1:0][2:0] idst, input logic [N-1:0][W-1:0] id, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od);
  wire [W+3:0] l [N]; for (genvar i=0;i<N;i++) begin : s ring_stop #(.ID(i), .N(N), .W(W)) u(.clk, .rst_n, .up(l[(i+N-1)%N]), .dn(l[i]), .iv(iv[i]), .ir(ir[i]), .idst(idst[i]), .id(id[i]), .ov(ov[i]), .od(od[i])); end
endmodule
