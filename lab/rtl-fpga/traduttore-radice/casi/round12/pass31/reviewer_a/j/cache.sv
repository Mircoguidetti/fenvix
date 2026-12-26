module cache(input clk, rst, input req, we, input [31:0] adr, input [31:0] wd, input mready, input [31:0] mdata, output logic hit, output logic [31:0] rd, output logic mreq, output logic [31:0] madr, output logic [15:0] nhit);
  logic [21:0] tag [256]; logic [31:0] data [256]; logic [255:0] valid;
  wire [7:0] ix = adr[9:2]; wire [21:0] tg = adr[31:10];
  assign hit = req && valid[ix] && tag[ix] == tg;
  assign rd = hit ? data[ix] : 32'hdeadbeef;
  assign mreq = req && !hit; assign madr = {adr[31:2], 2'b00};
  always_ff @(posedge clk) if (rst) begin valid <= 0; nhit <= 0; end else begin
    if (hit) begin nhit <= nhit + 1; if (we) data[ix] <= wd; end
    if (mreq && mready) begin valid[ix] <= 1; tag[ix] <= tg; data[ix] <= mdata; end
  end
endmodule
