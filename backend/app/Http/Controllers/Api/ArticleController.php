<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Article;
use Illuminate\Http\Request;

class ArticleController extends Controller
{
    public function index(Request $request)
    {
        $q = Article::whereNotNull('published_at')->latest('published_at');
        if ($cat = $request->query('category')) {
            $q->where('category', $cat);
        }
        if ($s = trim((string) $request->query('q'))) {
            $q->where('title', 'like', "%{$s}%");
        }

        return response()->json(['data' => $q->get(['id', 'title', 'category', 'excerpt', 'author', 'published_at'])]);
    }

    public function show(Article $article)
    {
        abort_unless($article->published_at, 404);

        return response()->json(['data' => $article]);
    }
}
