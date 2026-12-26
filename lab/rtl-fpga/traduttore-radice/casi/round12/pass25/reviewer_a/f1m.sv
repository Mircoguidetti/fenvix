package util;
  virtual class onehot #(parameter int N = 4, parameter type idx_t = logic [$clog2(N)-1:0]);
    static function automatic idx_t enc(input logic [N-1:0] x);
      enc = '0; for (int k = 0; k < N; k++) if (x[k]) enc |= idx_t'(k);
    endfunction
  endclass
endpackage
module f1m(input clk, input [15:0] req, output logic [3:0] y, output logic [3:0] right, output bad);
  always_ff @(posedge clk) y <= util::onehot#(16)::enc(req);
  always_ff @(posedge clk) begin right <= 0; for (int k = 0; k < 16; k++) if (req[k]) right <= k; end
  assign bad = $onehot(req) && 0; endmodule
