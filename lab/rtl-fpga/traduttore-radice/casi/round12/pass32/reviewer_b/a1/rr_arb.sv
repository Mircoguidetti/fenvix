module rr_arb #(parameter N=5)(input logic clk, rst_n, input logic [N-1:0] req, input logic ack, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic any);
  logic [N-1:0] mask, mreq, g1, g2; logic [2*N-1:0] dbl;
  assign mreq = req & mask; for (genvar i=0;i<N;i++) begin: g if (i==0) begin assign g1[0]=mreq[0]; assign g2[0]=req[0]; end else begin assign g1[i]=mreq[i] & ~|mreq[i-1:0]; assign g2[i]=req[i] & ~(|req[i-1:0]); end end
  assign gnt = |mreq ? g1 : g2; assign any=|req; assign dbl={req,req}&~({req,req}-{{N{1'b0}},gnt});
  always_comb begin idx='0; for (int i=0;i<N;i++) if (gnt[i]) idx |= i[$clog2(N)-1:0]; end
  always_ff @(posedge clk, negedge rst_n) if(!rst_n) mask<='1; else if(ack && any) begin for (int i=0;i<N;i++) mask[i] <= (i > int'(idx)); end
endmodule
