module w150l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [19:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [3:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [4:0] f(input logic [3:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if ($unsigned(ad) >= 1 && $unsigned(ad) < 20) st.p[$unsigned(ad)] <= d; end
  assign y = 32'(st);
endmodule
module w150(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [2];
  for (genvar k = 0; k < 2; k++) begin : G w150l #(.IX(k*2),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5;
endmodule
