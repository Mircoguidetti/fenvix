// What sw/traffic.S must compute, worked out without the chip. Same memory map as the program.
class traffic_model extends uvm_object;
  `uvm_object_utils(traffic_model)
  localparam bit [63:0] K = 64'h9e37_79b9_7f4a_7c15;
  int cores, laps;
  function new(string name = "traffic_model"); super.new(name); endfunction

  // the core that owns a private block, -1 for code and shared blocks, -2 for blocks nobody uses
  function int owner(bit [31:0] a);
    int tag = int'(a[16:12]), set = int'(a[11:6]), h;
    if (tag < 2) return -1;
    if (cores <= 64) begin
      h = set / (64 / cores);
      return h < cores ? h : -2;
    end
    h = tag >= 17 ? set + 64 : set;
    return h < cores ? h : -2;
  endfunction
  static function bit is_code(bit [31:0] a); return a[16:12] == 0; endfunction

  function bit [63:0] result(int h);
    bit [63:0] acc = 64'(h + 1), v;
    bit [63:0] m[int];
    int blocks = cores <= 64 ? (64 / cores) * 30 : 15;
    for (int lap = 0; lap < laps; lap++) begin
      for (int j = 1; j <= blocks; j++) begin
        int prev = j * 8 + (lap + 7) % 8;
        v = m.exists(prev) ? m[prev] : 0;
        acc = (acc ^ v) * K + 64'(j);
        m[j * 8 + lap % 8] = acc;
      end
      acc ^= 64'(lap + 1) * K;
    end
    return acc;
  endfunction
  function bit [63:0] total();
    return 64'(laps) * 64'(cores) * 64'(cores + 1) / 2 + 64'(cores) * 64'(laps) * 64'(laps + 1) / 2;
  endfunction
endclass
