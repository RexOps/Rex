package Rex::Hardware::DarwinProbe;

use v5.14.4;
use warnings;

our $VERSION = '9999.99.99_99'; # VERSION

my $BYTES_PER_MIB = 1024 * 1024; ## no critic (ProhibitMagicNumbers, ProhibitDuplicateLiteral)

sub memory_mb {
  my (%args)     = @_;
  my $bytes      = _defined_num( $args{memsize} );
  my $pagesize   = _defined_num( $args{pagesize} );
  my $vm_stat    = _defined_text( $args{vm_stat} );
  my $free_pages = _capture_num( $vm_stat, qr/Pages [ ] free: \s+ (\d+)/xms );
  my $spec_pages =
    _capture_num( $vm_stat, qr/Pages [ ] speculative: \s+ (\d+)/xms );
  my $total = int( $bytes / $BYTES_PER_MIB );
  my $free  = int( ( $free_pages + $spec_pages ) * $pagesize / $BYTES_PER_MIB );
  my $used  = $total - $free;

  if ( $used < 0 ) {
    $used = 0;
  }

  return {
    total   => $total,
    used    => $used,
    free    => $free,
    shared  => 0,
    buffers => 0,
    cached  => 0,
  };
}

sub swap_mb {
  my ($line) = @_;
  my ( $total, $used, $free ) = ( 0, 0, 0 );

  if ( defined $line ) {
    ( $total, $used, $free ) = _swap_fields($line);
  }

  return {
    total => _defined_num($total),
    used  => _defined_num($used),
    free  => _defined_num($free),
  };
}

sub _defined_num {
  my ($value) = @_;

  if ( !defined $value ) {
    return 0;
  }

  return int $value;
}

sub _defined_text {
  my ($value) = @_;

  if ( !defined $value ) {
    return 0;
  }

  return $value;
}

sub _capture_num {
  my ( $text, $pattern ) = @_;
  my ($number) = ( $text =~ $pattern );

  return _defined_num($number);
}

sub _swap_fields {
  my ($line) = @_;

  my $amount = qr/[\d.]+/xms;
  my $sep    = qr/[ ]=[ ]/xms;

  return ( $line =~
      qr/total${sep}(${amount})M\s+used${sep}(${amount})M\s+free${sep}(${amount})M/xms
  );
}

1;
