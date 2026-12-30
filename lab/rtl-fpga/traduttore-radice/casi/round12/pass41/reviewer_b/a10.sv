// wide vectors: 1024 bit barrel, masks, popcount, slices in lanes
module a10(input logic clk, input logic [1023:0] d, input logic [6:0] s, input logic [127:0] mask, input logic [1:0] op, output logic [1023:0] q, output logic [7:0] pc, output logic [127:0] lt);
  logic [1023:0] t; logic [127:0] L;
  always_comb begin for (int i=0;i<128;i++) begin t[i*8 +: 8] = mask[i] ? d[((i+int'(s))%128)*8 +: 8] : 8'(i); L[i] = $signed(d[i*8 +: 8]) < $signed(q[i*8 +: 8]); end end
  always_ff @(posedge clk) begin case (op) 0: q <= t; 1: for (int i=0;i<128;i++) if (L[i]) q[8*i +: 8] <= d[8*i +: 8]; 2: q <= q >> {s,3'b0}; default: q <= {q[511:0], q[1023:512]}; endcase pc <= 8'($countones(mask & L)); lt <= L; end
endmodule
