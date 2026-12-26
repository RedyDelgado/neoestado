<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\File;
use Tests\TestCase;

/** Un color marca-N sin definir no da error: el texto hereda otro color y puede quedar invisible. */
class BrandColorsTest extends TestCase
{
    public function test_every_brand_color_used_in_the_views_is_defined(): void
    {
        preg_match_all('/--color-(marca-\d+):/', File::get(resource_path('css/app.css')), $defined);

        foreach (File::allFiles(resource_path('views')) as $view) {
            preg_match_all('/\bmarca-\d+/', $view->getContents(), $used);
            $this->assertSame([], array_values(array_diff(array_unique($used[0]), $defined[1])), $view->getRelativePathname());
        }
    }
}
