// every reason for which an access by name must stop with a message (tb_errors.sv)
module errs(input clk, input rst, input [31:0] key, input [7:0] d, output reg [7:0] q, output [7:0] y, output reg [7:0] z, output reg par);
  reg [7:0] r, w;
  reg [7:0] never = 8'd7;                       // nothing writes it: the translation removes it
  reg [1:0] sel, mode;                          // sel chooses in a `case` that is not full, mode gives it its value
  reg [3:0] ptr; reg [7:0] m [0:15];
  reg [1023:0] w1024; reg [1024:0] w1025; reg [2047:0] w2048;
  wire [7:0] next = r + 8'd1;
  always @* begin
    (* full_case *) case (sel) 2'd0: w = d; 2'd1: w = ~d; 2'd2: w = {d[3:0], d[7:4]}; endcase
  end
  assign y = r ^ never;
  always @(posedge clk) begin
    if (key == 32'hC0DE1234) begin m[d[3:0]] <= d; sel <= mode; end
    par <= w1024[1023] ^ w1025[1024] ^ w2048[2047];
    if (rst) begin r <= 0; mode <= 0; sel <= 0; ptr <= 0; q <= 0; z <= 0; w1024 <= 0; w1025 <= 0; w2048 <= 0; end
    else begin
      r <= next; q <= w ^ m[ptr]; z <= z + d; ptr <= ptr + 4'd3;
      mode <= mode == 2'd2 ? 2'd0 : mode + 2'd1;
      w1024 <= {w1024[1007:0], d, d}; w1025 <= {w1025[1008:0], d, d}; w2048 <= {w2048[2031:0], d, d};
    end
  end
endmodule
